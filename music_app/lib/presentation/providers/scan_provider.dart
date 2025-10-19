import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/song/scan_music_library_usecase.dart';
import 'repository_providers.dart';
import 'song_provider.dart';

/// 音楽スキャンユースケースのProvider
final scanMusicLibraryUseCaseProvider =
    Provider<ScanMusicLibraryUseCase>((ref) {
  return ScanMusicLibraryUseCase(ref.watch(songRepositoryProvider));
});

/// スキャン状態を管理するStateNotifier
class ScanState {
  final bool isScanning;
  final String? errorMessage;
  final int? scannedCount;

  const ScanState({
    this.isScanning = false,
    this.errorMessage,
    this.scannedCount,
  });

  ScanState copyWith({
    bool? isScanning,
    String? errorMessage,
    int? scannedCount,
  }) {
    return ScanState(
      isScanning: isScanning ?? this.isScanning,
      errorMessage: errorMessage ?? this.errorMessage,
      scannedCount: scannedCount ?? this.scannedCount,
    );
  }
}

class ScanNotifier extends StateNotifier<ScanState> {
  final ScanMusicLibraryUseCase _scanUseCase;
  final Ref _ref;

  ScanNotifier(this._scanUseCase, this._ref) : super(const ScanState());

  /// 音楽ライブラリをスキャン
  Future<bool> scanLibrary() async {
    if (state.isScanning) {
      return false; // 既にスキャン中
    }

    state = state.copyWith(
      isScanning: true,
      errorMessage: null,
      scannedCount: null,
    );

    try {
      await _scanUseCase();

      state = state.copyWith(
        isScanning: false,
        scannedCount: 0, // TODO: 実際のスキャン数を返す
      );

      // 曲リストを再読み込み
      _ref.invalidate(allSongsProvider);

      return true;
    } catch (e) {
      state = state.copyWith(
        isScanning: false,
        errorMessage: 'スキャン中にエラーが発生しました: $e',
      );
      return false;
    }
  }
}

/// スキャン状態のProvider
final scanNotifierProvider =
    StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  final scanUseCase = ref.watch(scanMusicLibraryUseCaseProvider);
  return ScanNotifier(scanUseCase, ref);
});
