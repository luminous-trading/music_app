import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferencesを管理するユーティリティクラス
class PreferencesUtils {
  static const String _keyLockScreenControl = 'lock_screen_control_enabled';

  /// ロック画面コントロールの有効/無効を取得
  static Future<bool> getLockScreenControlEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLockScreenControl) ?? true; // デフォルトはON
  }

  /// ロック画面コントロールの有効/無効を保存
  static Future<void> setLockScreenControlEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLockScreenControl, enabled);
  }
}
