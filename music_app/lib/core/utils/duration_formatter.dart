/// 時間のフォーマットを行うユーティリティクラス
class DurationFormatter {
  /// DurationをMM:SS形式の文字列に変換
  static String format(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// DurationをHH:MM:SS形式の文字列に変換
  static String formatLong(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }

  /// 秒数をDurationに変換
  static Duration secondsToDuration(int seconds) {
    return Duration(seconds: seconds);
  }

  /// ミリ秒をDurationに変換
  static Duration millisecondsToDuration(int milliseconds) {
    return Duration(milliseconds: milliseconds);
  }

  /// Durationを秒数に変換
  static int durationToSeconds(Duration duration) {
    return duration.inSeconds;
  }

  /// Durationをミリ秒に変換
  static int durationToMilliseconds(Duration duration) {
    return duration.inMilliseconds;
  }
}
