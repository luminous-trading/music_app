import '../entities/artist.dart';
import '../entities/song.dart';

/// アーティストに関するデータアクセスのインターフェース
abstract class ArtistRepository {
  /// すべてのアーティストを取得
  Future<List<Artist>> getAllArtists({String? sortBy, bool ascending = true});

  /// アーティスト名で検索
  Future<List<Artist>> searchArtists(String query);

  /// アーティストの曲を取得
  Future<List<Song>> getSongsByArtist(String artistName);
}
