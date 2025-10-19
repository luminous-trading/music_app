import '../../repositories/playlist_repository.dart';

/// プレイリストから曲を削除するユースケース
class RemoveSongFromPlaylistUseCase {
  final PlaylistRepository _repository;

  RemoveSongFromPlaylistUseCase(this._repository);

  Future<void> call(int playlistId, int songId) async {
    await _repository.removeSongFromPlaylist(playlistId, songId);
  }
}
