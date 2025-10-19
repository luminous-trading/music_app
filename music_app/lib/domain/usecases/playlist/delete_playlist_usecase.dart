import '../../repositories/playlist_repository.dart';

/// プレイリストを削除するユースケース
class DeletePlaylistUseCase {
  final PlaylistRepository _repository;

  DeletePlaylistUseCase(this._repository);

  Future<void> call(int playlistId) async {
    await _repository.deletePlaylist(playlistId);
  }
}
