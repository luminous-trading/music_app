import '../../repositories/playlist_repository.dart';

/// プレイリストに曲を追加するユースケース
class AddSongToPlaylistUseCase {
  final PlaylistRepository _repository;

  AddSongToPlaylistUseCase(this._repository);

  Future<void> call(int playlistId, int songId) async {
    await _repository.addSongToPlaylist(playlistId, songId);
  }
}
