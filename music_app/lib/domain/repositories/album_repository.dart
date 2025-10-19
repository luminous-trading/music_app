import '../entities/album.dart';
import '../entities/song.dart';

/// アルバムに関するデータアクセスのインターフェース
abstract class AlbumRepository {
  /// すべてのアルバムを取得
  Future<List<Album>> getAllAlbums({String? sortBy, bool ascending = true});

  /// アルバム名で検索
  Future<List<Album>> searchAlbums(String query);

  /// アーティストのアルバムを取得
  Future<List<Album>> getAlbumsByArtist(String artist);

  /// アルバムの曲を取得
  Future<List<Song>> getSongsByAlbum(String albumName);
}
