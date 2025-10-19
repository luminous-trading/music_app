import 'dart:async';
import '../../entities/song.dart';
import '../../repositories/song_repository.dart';

/// 全曲を取得するユースケース
class GetAllSongsUseCase {
  final SongRepository _repository;

  GetAllSongsUseCase(this._repository);

  /// 全曲を取得
  Future<List<Song>> call({String? sortBy, bool ascending = true}) async {
    return await _repository.getAllSongs(sortBy: sortBy, ascending: ascending);
  }
}
