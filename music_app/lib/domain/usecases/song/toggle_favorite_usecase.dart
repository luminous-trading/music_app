import 'dart:async';
import '../../repositories/song_repository.dart';

/// お気に入り状態を切り替えるユースケース
class ToggleFavoriteUseCase {
  final SongRepository _repository;

  ToggleFavoriteUseCase(this._repository);

  /// お気に入り状態を切り替え
  Future<void> call(int songId) async {
    await _repository.toggleFavorite(songId);
  }
}
