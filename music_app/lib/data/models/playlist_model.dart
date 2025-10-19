import '../../domain/entities/playlist.dart';
import '../../core/constants/db_constants.dart';

/// プレイリストのデータモデル
class PlaylistModel {
  final int? id;
  final String name;
  final String? description;
  final String? coverImagePath;
  final int createdAt;
  final int updatedAt;

  const PlaylistModel({
    this.id,
    required this.name,
    this.description,
    this.coverImagePath,
    required this.createdAt,
    required this.updatedAt,
  });

  /// データベースのMapからモデルを作成
  factory PlaylistModel.fromMap(Map<String, dynamic> map) {
    return PlaylistModel(
      id: map[DbConstants.columnId] as int?,
      name: map[DbConstants.columnName] as String,
      description: map[DbConstants.columnDescription] as String?,
      coverImagePath: map[DbConstants.columnCoverImagePath] as String?,
      createdAt: map[DbConstants.columnCreatedAt] as int,
      updatedAt: map[DbConstants.columnUpdatedAt] as int,
    );
  }

  /// モデルをデータベースのMapに変換
  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.columnId: id,
      DbConstants.columnName: name,
      if (description != null) DbConstants.columnDescription: description,
      if (coverImagePath != null)
        DbConstants.columnCoverImagePath: coverImagePath,
      DbConstants.columnCreatedAt: createdAt,
      DbConstants.columnUpdatedAt: updatedAt,
    };
  }

  /// モデルをエンティティに変換
  Playlist toEntity(List<int> songIds) {
    return Playlist(
      id: id!,
      name: name,
      description: description,
      coverImagePath: coverImagePath,
      songIds: songIds,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAt),
    );
  }

  /// エンティティからモデルを作成
  factory PlaylistModel.fromEntity(Playlist entity) {
    return PlaylistModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      coverImagePath: entity.coverImagePath,
      createdAt: entity.createdAt.millisecondsSinceEpoch,
      updatedAt: entity.updatedAt.millisecondsSinceEpoch,
    );
  }
}
