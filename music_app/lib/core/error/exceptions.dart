/// アプリケーションの例外を表す基底クラス
class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, [this.code]);

  @override
  String toString() => code != null ? '[$code] $message' : message;
}

/// データベース関連の例外
class DatabaseException extends AppException {
  const DatabaseException(String message, [String? code])
      : super(message, code);
}

/// 音楽クエリ関連の例外
class AudioQueryException extends AppException {
  const AudioQueryException(String message, [String? code])
      : super(message, code);
}

/// パーミッション関連の例外
class PermissionException extends AppException {
  const PermissionException(String message, [String? code])
      : super(message, code);
}

/// ファイル関連の例外
class FileException extends AppException {
  const FileException(String message, [String? code]) : super(message, code);
}

/// キャッシュ関連の例外
class CacheException extends AppException {
  const CacheException(String message, [String? code]) : super(message, code);
}
