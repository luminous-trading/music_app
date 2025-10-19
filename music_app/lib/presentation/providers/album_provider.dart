import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/album.dart';
import '../../domain/entities/song.dart';
import 'repository_providers.dart';

/// 全アルバム一覧
final allAlbumsProvider = FutureProvider<List<Album>>((ref) async {
  final repository = ref.watch(albumRepositoryProvider);
  return await repository.getAllAlbums();
});

/// 特定アルバムの曲一覧
final albumSongsProvider =
    FutureProvider.family<List<Song>, String>((ref, albumName) async {
  final repository = ref.watch(albumRepositoryProvider);
  return await repository.getSongsByAlbum(albumName);
});

/// 特定アーティストのアルバム一覧
final albumsByArtistProvider =
    FutureProvider.family<List<Album>, String>((ref, artistName) async {
  final repository = ref.watch(albumRepositoryProvider);
  return await repository.getAlbumsByArtist(artistName);
});
