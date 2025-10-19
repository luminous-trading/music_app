import '../../repositories/playlist_repository.dart';

/// プレイリストを作成するユースケース
class CreatePlaylistUseCase {
  final PlaylistRepository _repository;

  CreatePlaylistUseCase(this._repository);

  Future<int> call(String name, {String? description}) async {
    return await _repository.createPlaylist(name, description: description);
  }
}
