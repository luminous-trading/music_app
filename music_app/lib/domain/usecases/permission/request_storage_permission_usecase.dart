import 'dart:async';
import '../../../core/utils/permission_utils.dart';

/// ストレージ権限を要求するユースケース
class RequestStoragePermissionUseCase {
  /// ストレージ権限を要求
  Future<bool> call() async {
    return await PermissionUtils.requestStoragePermission();
  }
}

/// ストレージ権限を確認するユースケース
class CheckStoragePermissionUseCase {
  /// ストレージ権限を確認
  Future<bool> call() async {
    return await PermissionUtils.hasStoragePermission();
  }
}
