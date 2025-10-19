import '../entities/lyrics.dart';

/// 歌詞に関するデータアクセスのインターフェース
abstract class LyricsRepository {
  /// 曲IDで歌詞を取得
  Future<Lyrics?> getLyricsBySongId(int songId);

  /// 歌詞を保存
  Future<void> saveLyrics(Lyrics lyrics);

  /// 歌詞を削除
  Future<void> deleteLyrics(int songId);
}
