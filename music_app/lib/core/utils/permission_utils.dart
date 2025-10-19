import 'package:permission_handler/permission_handler.dart';

/// パーミッション管理のユーティリティクラス
class PermissionUtils {
  /// ストレージへのアクセス権限を要求
  static Future<bool> requestStoragePermission() async {
    // Android 13 (API 33) 以上の場合はaudio権限、それ以外はstorage権限
    // 簡略化のため、両方の権限をリクエスト
    final audioStatus = await Permission.audio.request();
    final storageStatus = await Permission.storage.request();

    return audioStatus.isGranted || storageStatus.isGranted;
  }

  /// ストレージへのアクセス権限を確認
  static Future<bool> hasStoragePermission() async {
    final audioGranted = await Permission.audio.isGranted;
    final storageGranted = await Permission.storage.isGranted;

    return audioGranted || storageGranted;
  }

  /// パーミッションが永久に拒否されているか確認
  static Future<bool> isPermissionPermanentlyDenied() async {
    final audioDenied = await Permission.audio.isPermanentlyDenied;
    final storageDenied = await Permission.storage.isPermanentlyDenied;

    return audioDenied || storageDenied;
  }

  /// アプリ設定画面を開く
  static Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
