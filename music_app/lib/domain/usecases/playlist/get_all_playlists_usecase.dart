import 'dart:async';
import '../../entities/playlist.dart';
import '../../repositories/playlist_repository.dart';

/// 全プレイリストを取得するユースケース
class GetAllPlaylistsUseCase {
  final PlaylistRepository _repository;

  GetAllPlaylistsUseCase(this._repository);

  /// 全プレイリストを取得
  Future<List<Playlist>> call() async {
    return await _repository.getAllPlaylists();
  }
}
