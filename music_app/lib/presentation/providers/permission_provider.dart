import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/usecases/permission/request_storage_permission_usecase.dart';

/// 権限要求ユースケースのProvider
final requestStoragePermissionUseCaseProvider =
    Provider<RequestStoragePermissionUseCase>((ref) {
  return RequestStoragePermissionUseCase();
});

/// 権限確認ユースケースのProvider
final checkStoragePermissionUseCaseProvider =
    Provider<CheckStoragePermissionUseCase>((ref) {
  return CheckStoragePermissionUseCase();
});

/// ストレージ権限の状態を管理するProvider
final storagePermissionProvider = FutureProvider<bool>((ref) async {
  final useCase = ref.watch(checkStoragePermissionUseCaseProvider);
  return await useCase();
});

/// 権限要求アクションのProvider
final requestPermissionActionProvider =
    Provider<Future<bool> Function()>((ref) {
  return () async {
    final useCase = ref.read(requestStoragePermissionUseCaseProvider);
    final granted = await useCase();

    // 権限状態を更新
    ref.invalidate(storagePermissionProvider);
    return granted;
  };
});
