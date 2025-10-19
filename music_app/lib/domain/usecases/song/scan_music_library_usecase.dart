import 'dart:async';
import '../../repositories/song_repository.dart';

/// 音楽ライブラリをスキャンするユースケース
class ScanMusicLibraryUseCase {
  final SongRepository _repository;

  ScanMusicLibraryUseCase(this._repository);

  /// 音楽ライブラリをスキャンしてデータベースに保存
  Future<void> call() async {
    await _repository.scanMusicLibrary();
  }
}
