/// アプリケーション全体で使用される定数
class AppConstants {
  // データベース関連
  static const String dbName = 'music_app.db';
  static const int dbVersion = 1;

  // アプリケーション情報
  static const String appName = 'Music Manager';
  static const String appVersion = '1.0.0';

  // 機能設定
  static const int maxSearchHistoryCount = 10;
  static const int scanBatchSize = 100;

  // タイムアウト設定
  static const Duration defaultTimeout = Duration(seconds: 30);

  // ページング設定
  static const int defaultPageSize = 50;
}
