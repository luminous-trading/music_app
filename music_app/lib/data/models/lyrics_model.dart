import '../../domain/entities/lyrics.dart';
import '../../core/constants/db_constants.dart';

/// 歌詞のデータモデル
class LyricsModel {
  final int? id;
  final int songId;
  final String content;
  final int isTimestamped;
  final String? source;
  final int createdAt;
  final int updatedAt;

  const LyricsModel({
    this.id,
    required this.songId,
    required this.content,
    this.isTimestamped = 0,
    this.source,
    required this.createdAt,
    required this.updatedAt,
  });

  /// データベースのMapからモデルを作成
  factory LyricsModel.fromMap(Map<String, dynamic> map) {
    return LyricsModel(
      id: map[DbConstants.columnId] as int?,
      songId: map[DbConstants.columnSongId] as int,
      content: map[DbConstants.columnContent] as String,
      isTimestamped: map[DbConstants.columnIsTimestamped] as int? ?? 0,
      source: map[DbConstants.columnSource] as String?,
      createdAt: map[DbConstants.columnCreatedAt] as int,
      updatedAt: map[DbConstants.columnUpdatedAt] as int,
    );
  }

  /// モデルをデータベースのMapに変換
  Map<String, dynamic> toMap() {
    return {
      if (id != null) DbConstants.columnId: id,
      DbConstants.columnSongId: songId,
      DbConstants.columnContent: content,
      DbConstants.columnIsTimestamped: isTimestamped,
      if (source != null) DbConstants.columnSource: source,
      DbConstants.columnCreatedAt: createdAt,
      DbConstants.columnUpdatedAt: updatedAt,
    };
  }

  /// モデルをエンティティに変換
  Lyrics toEntity({Map<Duration, String>? timestamps}) {
    return Lyrics(
      songId: songId,
      content: content,
      isTimestamped: isTimestamped == 1,
      timestamps: timestamps,
      source: source ?? 'unknown',
    );
  }

  /// エンティティからモデルを作成
  factory LyricsModel.fromEntity(Lyrics entity) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return LyricsModel(
      songId: entity.songId,
      content: entity.content,
      isTimestamped: entity.isTimestamped ? 1 : 0,
      source: entity.source,
      createdAt: now,
      updatedAt: now,
    );
  }
}
