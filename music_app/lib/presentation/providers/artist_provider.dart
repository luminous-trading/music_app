import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/artist.dart';
import '../../domain/entities/song.dart';
import 'repository_providers.dart';

/// 全アーティスト一覧
final allArtistsProvider = FutureProvider<List<Artist>>((ref) async {
  final repository = ref.watch(artistRepositoryProvider);
  return await repository.getAllArtists();
});

/// 特定アーティストの曲一覧
final artistSongsProvider =
    FutureProvider.family<List<Song>, String>((ref, artistName) async {
  final repository = ref.watch(songRepositoryProvider);
  return await repository.getSongsByArtist(artistName);
});
