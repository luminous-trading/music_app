import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/song_repository.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../../domain/repositories/artist_repository.dart';
import '../../domain/repositories/album_repository.dart';
import '../../data/repositories/song_repository_impl.dart';
import '../../data/repositories/playlist_repository_impl.dart';
import '../../data/repositories/artist_repository_impl.dart';
import '../../data/repositories/album_repository_impl.dart';
import 'database_provider.dart';

/// 曲リポジトリのProvider
final songRepositoryProvider = Provider<SongRepository>((ref) {
  final database = ref.watch(databaseProvider);
  final audioQuery = ref.watch(audioQueryProvider);
  return SongRepositoryImpl(database, audioQuery);
});

/// プレイリストリポジトリのProvider
final playlistRepositoryProvider = Provider<PlaylistRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return PlaylistRepositoryImpl(database);
});

/// アーティストリポジトリのProvider
final artistRepositoryProvider = Provider<ArtistRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return ArtistRepositoryImpl(database);
});

/// アルバムリポジトリのProvider
final albumRepositoryProvider = Provider<AlbumRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return AlbumRepositoryImpl(database);
});
