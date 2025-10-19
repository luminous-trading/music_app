import '../../repositories/playlist_repository.dart';

/// プレイリスト内の曲順を変更するユースケース
class ReorderPlaylistSongsUseCase {
  final PlaylistRepository _repository;

  ReorderPlaylistSongsUseCase(this._repository);

  Future<void> call(int playlistId, int oldIndex, int newIndex) async {
    await _repository.reorderPlaylistSongs(playlistId, oldIndex, newIndex);
  }
}
