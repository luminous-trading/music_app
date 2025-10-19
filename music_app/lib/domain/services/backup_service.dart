import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../entities/playlist.dart';
import '../entities/song.dart';
import '../repositories/song_repository.dart';
import '../repositories/playlist_repository.dart';

class BackupService {
  final SongRepository _songRepository;
  final PlaylistRepository _playlistRepository;

  BackupService(this._songRepository, this._playlistRepository);

  Future<File> exportToJson() async {
    final songs = await _songRepository.getAllSongs();
    final playlists = await _playlistRepository.getAllPlaylists();

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'favorites': songs
          .where((s) => s.isFavorite)
          .map((s) => {
                'filePath': s.filePath,
                'audioId': s.id,
              })
          .toList(),
      'playlists': playlists
          .map((p) => {
                'name': p.name,
                'description': p.description,
                'songFilePaths': p.songIds
                    .map((id) => songs.firstWhere((s) => s.id == id).filePath)
                    .toList(),
              })
          .toList(),
    };

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/music_app_backup.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file;
  }

  Future<void> shareBackup() async {
    final file = await exportToJson();
    await Share.shareXFiles([XFile(file.path)], text: 'Music App Backup');
  }

  Future<String> importFromJson() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.single.path == null) {
      return 'キャンセルしました';
    }
    final file = File(result.files.single.path!);
    final jsonMap =
        jsonDecode(await file.readAsString()) as Map<String, dynamic>;

    final favorites = (jsonMap['favorites'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    final playlists = (jsonMap['playlists'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    // 復元: お気に入り
    for (final fav in favorites) {
      final filePath = fav['filePath'] as String?;
      final audioId = fav['audioId'] as int?;
      Song? song;
      if (filePath != null) {
        song = await _songRepository.getSongByFilePath(filePath);
      }
      song ??= audioId != null
          ? await _songRepository.getSongByAudioId(audioId)
          : null;
      if (song != null && !song.isFavorite) {
        await _songRepository.toggleFavorite(song.id);
      }
    }

    // 復元: プレイリスト
    for (final p in playlists) {
      final name = p['name'] as String?;
      if (name == null || name.trim().isEmpty) continue;
      final description = p['description'] as String?;
      final songFilePaths =
          (p['songFilePaths'] as List<dynamic>? ?? []).cast<String>();

      final playlistId = await _playlistRepository.createPlaylist(
        name,
        description: description,
      );

      for (final filePath in songFilePaths) {
        final song = await _songRepository.getSongByFilePath(filePath);
        if (song != null) {
          await _playlistRepository.addSongToPlaylist(playlistId, song.id);
        }
      }
    }

    return '復元が完了しました';
  }
}
