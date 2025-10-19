import '../../domain/entities/playlist.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../../core/constants/db_constants.dart';
import '../datasources/local/database/app_database.dart';
import '../models/playlist_model.dart';

/// プレイリストリポジトリの実装
class PlaylistRepositoryImpl implements PlaylistRepository {
  final AppDatabase _database;

  PlaylistRepositoryImpl(this._database);

  @override
  Future<List<Playlist>> getAllPlaylists() async {
    final db = await _database.database;
    final maps = await db.query(DbConstants.tablePlaylists);

    final playlists = <Playlist>[];
    for (final map in maps) {
      final model = PlaylistModel.fromMap(map);
      final songIds = await getPlaylistSongIds(model.id!);
      playlists.add(model.toEntity(songIds));
    }

    return playlists;
  }

  @override
  Future<Playlist?> getPlaylistById(int id) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tablePlaylists,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final model = PlaylistModel.fromMap(maps.first);
    final songIds = await getPlaylistSongIds(id);
    return model.toEntity(songIds);
  }

  @override
  Future<int> createPlaylist(String name, {String? description}) async {
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    return await db.insert(
      DbConstants.tablePlaylists,
      {
        DbConstants.columnName: name,
        if (description != null) DbConstants.columnDescription: description,
        DbConstants.columnCreatedAt: now,
        DbConstants.columnUpdatedAt: now,
      },
    );
  }

  @override
  Future<void> updatePlaylist(Playlist playlist) async {
    final db = await _database.database;
    final model = PlaylistModel.fromEntity(playlist);

    await db.update(
      DbConstants.tablePlaylists,
      model.toMap(),
      where: '${DbConstants.columnId} = ?',
      whereArgs: [playlist.id],
    );
  }

  @override
  Future<void> deletePlaylist(int id) async {
    final db = await _database.database;

    await db.delete(
      DbConstants.tablePlaylists,
      where: '${DbConstants.columnId} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> addSongToPlaylist(int playlistId, int songId) async {
    final db = await _database.database;
    final songIds = await getPlaylistSongIds(playlistId);
    final position = songIds.length;

    await db.insert(
      DbConstants.tablePlaylistSongs,
      {
        DbConstants.columnPlaylistId: playlistId,
        DbConstants.columnSongId: songId,
        DbConstants.columnPosition: position,
        DbConstants.columnAddedAt: DateTime.now().millisecondsSinceEpoch,
      },
    );

    // プレイリストの更新日時を更新
    await _updatePlaylistTimestamp(playlistId);
  }

  @override
  Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
    final db = await _database.database;

    await db.delete(
      DbConstants.tablePlaylistSongs,
      where:
          '${DbConstants.columnPlaylistId} = ? AND ${DbConstants.columnSongId} = ?',
      whereArgs: [playlistId, songId],
    );

    // プレイリストの更新日時を更新
    await _updatePlaylistTimestamp(playlistId);
  }

  @override
  Future<void> reorderPlaylistSongs(
      int playlistId, int oldIndex, int newIndex) async {
    final db = await _database.database;
    final songIds = await getPlaylistSongIds(playlistId);

    if (oldIndex < 0 ||
        oldIndex >= songIds.length ||
        newIndex < 0 ||
        newIndex >= songIds.length) {
      return;
    }

    // 曲の順序を入れ替え
    final songId = songIds.removeAt(oldIndex);
    songIds.insert(newIndex, songId);

    // 全ての曲の位置を更新
    await db.transaction((txn) async {
      for (var i = 0; i < songIds.length; i++) {
        await txn.update(
          DbConstants.tablePlaylistSongs,
          {DbConstants.columnPosition: i},
          where:
              '${DbConstants.columnPlaylistId} = ? AND ${DbConstants.columnSongId} = ?',
          whereArgs: [playlistId, songIds[i]],
        );
      }
    });

    await _updatePlaylistTimestamp(playlistId);
  }

  @override
  Future<List<int>> getPlaylistSongIds(int playlistId) async {
    final db = await _database.database;
    final maps = await db.query(
      DbConstants.tablePlaylistSongs,
      where: '${DbConstants.columnPlaylistId} = ?',
      whereArgs: [playlistId],
      orderBy: '${DbConstants.columnPosition} ASC',
    );

    return maps.map((map) => map[DbConstants.columnSongId] as int).toList();
  }

  Future<void> _updatePlaylistTimestamp(int playlistId) async {
    final db = await _database.database;
    await db.update(
      DbConstants.tablePlaylists,
      {DbConstants.columnUpdatedAt: DateTime.now().millisecondsSinceEpoch},
      where: '${DbConstants.columnId} = ?',
      whereArgs: [playlistId],
    );
  }
}
