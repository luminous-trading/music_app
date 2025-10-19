/// アプリケーションの失敗を表す基底クラス
abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

/// データベース関連の失敗
class DatabaseFailure extends Failure {
  const DatabaseFailure(String message) : super(message);
}

/// 音楽クエリ関連の失敗
class AudioQueryFailure extends Failure {
  const AudioQueryFailure(String message) : super(message);
}

/// パーミッション関連の失敗
class PermissionFailure extends Failure {
  const PermissionFailure(String message) : super(message);
}

/// ファイルが見つからない失敗
class FileNotFoundFailure extends Failure {
  const FileNotFoundFailure(String message) : super(message);
}

/// ネットワーク関連の失敗
class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

/// キャッシュ関連の失敗
class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

/// 未知のエラー
class UnknownFailure extends Failure {
  const UnknownFailure(String message) : super(message);
}
