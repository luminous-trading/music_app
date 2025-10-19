import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/permission_provider.dart';
import '../../../core/utils/permission_utils.dart';

/// 権限チェック画面（初回起動時）
class PermissionCheckPage extends ConsumerStatefulWidget {
  final Widget child;

  const PermissionCheckPage({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<PermissionCheckPage> createState() =>
      _PermissionCheckPageState();
}

class _PermissionCheckPageState extends ConsumerState<PermissionCheckPage> {
  @override
  void initState() {
    super.initState();
    // 初回起動時に権限をチェック
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermission();
    });
  }

  Future<void> _checkPermission() async {
    final hasPermission = await PermissionUtils.hasStoragePermission();

    if (!hasPermission && mounted) {
      _showPermissionDialog();
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('ストレージ権限'),
        content: const Text(
          '音楽ファイルにアクセスするため、ストレージ権限を許可してください。\n\n'
          'この権限を許可しないと、アプリの機能を利用できません。',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showPermissionDeniedMessage();
            },
            child: const Text('後で'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _requestPermission();
            },
            child: const Text('許可する'),
          ),
        ],
      ),
    );
  }

  Future<void> _requestPermission() async {
    final requestAction = ref.read(requestPermissionActionProvider);
    final granted = await requestAction();

    if (!granted && mounted) {
      final isPermanentlyDenied =
          await PermissionUtils.isPermissionPermanentlyDenied();

      if (isPermanentlyDenied) {
        _showSettingsDialog();
      } else {
        _showPermissionDeniedMessage();
      }
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('設定が必要です'),
        content: const Text(
          'ストレージ権限が拒否されています。\n'
          'アプリの設定画面から権限を許可してください。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await PermissionUtils.openSettings();
            },
            child: const Text('設定を開く'),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ストレージ権限が拒否されました。一部の機能が利用できません。'),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
