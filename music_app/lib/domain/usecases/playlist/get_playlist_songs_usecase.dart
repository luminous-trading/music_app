import '../../entities/song.dart';
import '../../repositories/song_repository.dart';
import '../../repositories/playlist_repository.dart';

/// プレイリストの曲を取得するユースケース
class GetPlaylistSongsUseCase {
  final PlaylistRepository _playlistRepository;
  final SongRepository _songRepository;

  GetPlaylistSongsUseCase(this._playlistRepository, this._songRepository);

  Future<List<Song>> call(int playlistId) async {
    final songIds = await _playlistRepository.getPlaylistSongIds(playlistId);
    final songs = <Song>[];

    for (final songId in songIds) {
      final song = await _songRepository.getSongById(songId);
      if (song != null) {
        songs.add(song);
      }
    }

    return songs;
  }
}
