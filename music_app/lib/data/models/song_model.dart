import '../../domain/entities/song.dart';
import '../../core/constants/db_constants.dart';

/// 曲のデータモデル（データベースとのマッピング用）
class SongModel {
  final int? id;
  final int audioId;
  final String title;
  final String artist;
  final String album;
  final int duration;
  final String filePath;
  final String? albumArtUri;
  final int? year;
  final int? trackNumber;
  final int isFavorite;
  final int playCount;
  final int? lastPlayedAt;
  final int addedAt;
  final int createdAt;
  final int updatedAt;

  const SongModel({
    this.id,
    required this.audioId,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.filePath,
    this.albumArtUri,
    this.year,
    this.trackNumber,
    this.isFavorite = 0,
    this.playCount = 0,
    this.lastPlayedAt,
    required this.addedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// データベースのMapからモデルを作成
  factory SongModel.fromMap(Map<String, dynamic> map) {
    return SongModel(
      id: map[DbConstants.columnId] as int?,
      audioId: map[DbConstants.columnAudioId] as int,
      title: map[DbConstants.columnTitle] as String,
      artist: map[DbConstants.columnArtist] as String,
      album: map[DbConstants.columnAlbum] as String,
      duration: map[DbConstants.columnDuration] as int,
      filePath: map[DbConstants.columnFilePath] as String,
      albumArtUri: map[DbConstants.columnAlbumArtUri] as String?,
      year: map[DbConstants.columnYear] as int?,
      trackNumber: map[DbConstants.columnTrackNumber] as int?,
      isFavorite: map[DbConstants.columnIsFavorite] as int? ?? 0,
      playCount: map[DbConstants.columnPlayCount] as int? ?? 0,
      lastPlayedAt: map[DbConstants.columnLastPlayedAt] as int?,
      addedAt: map[DbConstants.columnAddedAt] as int,
      createdAt: map[DbConstants.columnCreatedAt] as int,
      updatedAt: map[DbConstants.columnUpdatedAt] as int,
    );
  }

  /// モデルをデータベースのMapに変換
  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.columnId: id,
      DbConstants.columnAudioId: audioId,
      DbConstants.columnTitle: title,
      DbConstants.columnArtist: artist,
      DbConstants.columnAlbum: album,
      DbConstants.columnDuration: duration,
      DbConstants.columnFilePath: filePath,
      if (albumArtUri != null) DbConstants.columnAlbumArtUri: albumArtUri,
      if (year != null) DbConstants.columnYear: year,
      if (trackNumber != null) DbConstants.columnTrackNumber: trackNumber,
      DbConstants.columnIsFavorite: isFavorite,
      DbConstants.columnPlayCount: playCount,
      if (lastPlayedAt != null) DbConstants.columnLastPlayedAt: lastPlayedAt,
      DbConstants.columnAddedAt: addedAt,
      DbConstants.columnCreatedAt: createdAt,
      DbConstants.columnUpdatedAt: updatedAt,
    };
  }

  /// モデルをエンティティに変換
  Song toEntity() {
    return Song(
      id: id!,
      title: title,
      artist: artist,
      album: album,
      duration: Duration(milliseconds: duration), // ミリ秒単位で保存されている
      filePath: filePath,
      albumArtUri: albumArtUri,
      year: year,
      trackNumber: trackNumber,
      isFavorite: isFavorite == 1,
      playCount: playCount,
      lastPlayedAt: lastPlayedAt != null
          ? DateTime.fromMillisecondsSinceEpoch(lastPlayedAt!)
          : null,
      addedAt: DateTime.fromMillisecondsSinceEpoch(addedAt),
    );
  }

  /// エンティティからモデルを作成
  factory SongModel.fromEntity(Song entity) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return SongModel(
      id: entity.id,
      audioId: entity.id,
      title: entity.title,
      artist: entity.artist,
      album: entity.album,
      duration: entity.duration.inMilliseconds, // ミリ秒単位で保存
      filePath: entity.filePath,
      albumArtUri: entity.albumArtUri,
      year: entity.year,
      trackNumber: entity.trackNumber,
      isFavorite: entity.isFavorite ? 1 : 0,
      playCount: entity.playCount,
      lastPlayedAt: entity.lastPlayedAt?.millisecondsSinceEpoch,
      addedAt: entity.addedAt.millisecondsSinceEpoch,
      createdAt: now,
      updatedAt: now,
    );
  }
}
