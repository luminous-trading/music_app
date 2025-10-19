import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/song.dart';
import '../../domain/usecases/song/get_all_songs_usecase.dart';
import '../../domain/usecases/song/toggle_favorite_usecase.dart';
import 'repository_providers.dart';

final getAllSongsUseCaseProvider = Provider<GetAllSongsUseCase>((ref) {
  return GetAllSongsUseCase(ref.watch(songRepositoryProvider));
});

final toggleFavoriteUseCaseProvider = Provider<ToggleFavoriteUseCase>((ref) {
  return ToggleFavoriteUseCase(ref.watch(songRepositoryProvider));
});

final allSongsProvider = FutureProvider<List<Song>>((ref) async {
  final useCase = ref.watch(getAllSongsUseCaseProvider);
  return await useCase();
});

/// 特定の曲のお気に入り状態を監視するためのProvider
final isSongFavoriteProvider = Provider.family<bool, int>((ref, songId) {
  final allSongs = ref.watch(allSongsProvider).value;
  if (allSongs == null) return false;

  try {
    return allSongs.firstWhere((song) => song.id == songId).isFavorite;
  } catch (e) {
    return false;
  }
});

/// お気に入り切り替えアクションをトリガーするProvider
final toggleFavoriteProvider =
    Provider.family<Future<void> Function(), int>((ref, songId) {
  return () async {
    try {
      final toggleUseCase = ref.read(toggleFavoriteUseCaseProvider);
      await toggleUseCase(songId);

      // 成功したら全曲リストを再取得してUIを更新
      ref.invalidate(allSongsProvider);
    } catch (e) {
      // エラーハンドリング
      print('Failed to toggle favorite: $e');
    }
  };
});
