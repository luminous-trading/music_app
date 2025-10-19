import '../../domain/entities/artist.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/artist_repository.dart';
import '../../core/constants/db_constants.dart';
import '../datasources/local/database/app_database.dart';
import '../models/song_model.dart';

/// アーティストリポジトリの実装
class ArtistRepositoryImpl implements ArtistRepository {
  final AppDatabase _database;

  ArtistRepositoryImpl(this._database);

  @override
  Future<List<Artist>> getAllArtists(
      {String? sortBy, bool ascending = true}) async {
    final db = await _database.database;

    String orderByClause = 'name ASC';
    if (sortBy != null) {
      final direction = ascending ? 'ASC' : 'DESC';
      orderByClause = '$sortBy $direction';
    }

    // アーティストごとに曲数とアルバム数を集計
    final result = await db.rawQuery('''
      SELECT 
        ${DbConstants.columnArtist} as name,
        COUNT(*) as song_count,
        COUNT(DISTINCT ${DbConstants.columnAlbum}) as album_count
      FROM ${DbConstants.tableSongs}
      GROUP BY ${DbConstants.columnArtist}
      ORDER BY $orderByClause
    ''');

    return result.map((map) {
      return Artist(
        name: map['name'] as String,
        songCount: map['song_count'] as int,
        albumCount: map['album_count'] as int,
        artistImageUri: null, // 代表アルバムアートは後で実装
      );
    }).toList();
  }

  @override
  Future<List<Artist>> searchArtists(String query) async {
    final db = await _database.database;

    final result = await db.rawQuery('''
      SELECT 
        ${DbConstants.columnArtist} as name,
        COUNT(*) as song_count,
        COUNT(DISTINCT ${DbConstants.columnAlbum}) as album_count
      FROM ${DbConstants.tableSongs}
      WHERE ${DbConstants.columnArtist} LIKE ?
      GROUP BY ${DbConstants.columnArtist}
      ORDER BY name ASC
    ''', ['%$query%']);

    return result.map((map) {
      return Artist(
        name: map['name'] as String,
        songCount: map['song_count'] as int,
        albumCount: map['album_count'] as int,
        artistImageUri: null,
      );
    }).toList();
  }

  @override
  Future<List<Song>> getSongsByArtist(String artistName) async {
    final db = await _database.database;

    final maps = await db.query(
      DbConstants.tableSongs,
      where: '${DbConstants.columnArtist} = ?',
      whereArgs: [artistName],
      orderBy:
          '${DbConstants.columnAlbum} ASC, ${DbConstants.columnTrackNumber} ASC, ${DbConstants.columnTitle} ASC',
    );

    return maps.map((map) => SongModel.fromMap(map).toEntity()).toList();
  }
}
