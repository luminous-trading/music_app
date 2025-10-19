import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/scan_provider.dart';
import '../../providers/permission_provider.dart';
import '../../providers/song_provider.dart';
import '../../providers/audio_player_provider.dart';
import '../../providers/database_provider.dart';
import '../../../core/utils/permission_utils.dart';
import '../../../core/utils/preferences_utils.dart';
import '../../providers/backup_provider.dart';
import '../../providers/playlist_provider.dart';
import '../../providers/song_provider.dart';

/// 設定ページ
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _lockScreenControlEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final enabled = await PreferencesUtils.getLockScreenControlEnabled();
    setState(() {
      _lockScreenControlEnabled = enabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('設定'),
      ),
      body: ListView(
        children: [
          _buildSection(
            context,
            title: 'ライブラリ',
            children: [
              ListTile(
                leading: scanState.isScanning
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                title: const Text('音楽ライブラリを再スキャン'),
                subtitle: scanState.isScanning
                    ? const Text('スキャン中...')
                    : const Text('デバイス内の音楽ファイルを再検索します'),
                enabled: !scanState.isScanning,
                onTap: () async {
                  // 権限チェック
                  final hasPermission =
                      await PermissionUtils.hasStoragePermission();
                  if (!hasPermission) {
                    if (context.mounted) {
                      _showPermissionRequiredDialog(context, ref);
                    }
                    return;
                  }

                  // スキャン実行
                  final success = await ref
                      .read(scanNotifierProvider.notifier)
                      .scanLibrary();

                  if (context.mounted) {
                    if (success) {
                      _showSnackBar(context, 'スキャンが完了しました');
                    } else if (scanState.errorMessage != null) {
                      _showSnackBar(context, scanState.errorMessage!);
                    }
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.folder),
                title: const Text('スキャン対象フォルダ'),
                subtitle: const Text('音楽ファイルを検索するフォルダを設定'),
                onTap: () {
                  _showSnackBar(context, 'フォルダ選択機能は今後実装予定です');
                },
              ),
            ],
          ),
          _buildSection(
            context,
            title: '外観',
            children: [
              ListTile(
                leading: const Icon(Icons.palette),
                title: const Text('テーマ'),
                subtitle: const Text('ライト / ダーク / システム設定'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  _showThemeDialog(context);
                },
              ),
            ],
          ),
          _buildSection(
            context,
            title: '再生',
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.lock_outline),
                title: const Text('ロック画面コントロール'),
                subtitle: const Text('ロック画面や通知領域での操作を有効化\n（誤操作防止のため無効化できます）'),
                value: _lockScreenControlEnabled,
                onChanged: (value) async {
                  setState(() {
                    _lockScreenControlEnabled = value;
                  });

                  // 設定を保存
                  await PreferencesUtils.setLockScreenControlEnabled(value);

                  // AudioPlayerServiceに設定を反映
                  final audioService = ref.read(audioPlayerServiceProvider);
                  audioService.setLockScreenControlEnabled(value);

                  if (mounted) {
                    _showSnackBar(
                      context,
                      value ? 'ロック画面コントロールを有効にしました' : 'ロック画面コントロールを無効にしました',
                    );
                  }
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.headphones),
                title: const Text('ヘッドフォン自動再生'),
                subtitle: const Text('ヘッドフォン接続時に自動的に再生を開始'),
                value: false,
                onChanged: (value) {
                  _showSnackBar(context, '設定保存機能は今後実装予定です');
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration),
                title: const Text('触覚フィードバック'),
                subtitle: const Text('操作時に振動で通知'),
                value: true,
                onChanged: (value) {
                  _showSnackBar(context, '設定保存機能は今後実装予定です');
                },
              ),
            ],
          ),
          _buildSection(
            context,
            title: 'データ',
            children: [
              ListTile(
                leading: const Icon(Icons.delete_sweep),
                title: const Text('キャッシュをクリア'),
                subtitle: const Text('アルバムアートなどのキャッシュを削除'),
                onTap: () {
                  _showClearCacheDialog(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.download),
                title: const Text('バックアップをエクスポート'),
                subtitle: const Text('お気に入り・プレイリストをJSONで保存/共有'),
                onTap: () async {
                  final svc = ref.read(backupServiceProvider);
                  try {
                    await svc.shareBackup();
                    if (mounted) _showSnackBar(context, 'バックアップを作成しました');
                  } catch (e) {
                    if (mounted) _showSnackBar(context, 'バックアップに失敗: $e');
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.upload),
                title: const Text('バックアップから復元'),
                subtitle: const Text('JSONファイルを選択して復元'),
                onTap: () async {
                  final svc = ref.read(backupServiceProvider);
                  try {
                    final msg = await svc.importFromJson();
                    // 復元結果を即時反映
                    ref.invalidate(allSongsProvider);
                    ref.invalidate(allPlaylistsProvider);
                    if (mounted) _showSnackBar(context, msg);
                  } catch (e) {
                    if (mounted) _showSnackBar(context, '復元に失敗: $e');
                  }
                },
              ),
            ],
          ),
          _buildSection(
            context,
            title: '情報',
            children: [
              ListTile(
                leading: const Icon(Icons.info),
                title: const Text('バージョン'),
                subtitle: Text(AppConstants.appVersion),
              ),
              ListTile(
                leading: const Icon(Icons.description),
                title: const Text('ライセンス'),
                onTap: () {
                  showLicensePage(context: context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  void _showPermissionRequiredDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('権限が必要です'),
        content: const Text('音楽ファイルをスキャンするには、ストレージ権限が必要です。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final requestAction = ref.read(requestPermissionActionProvider);
              await requestAction();
            },
            child: const Text('権限を許可'),
          ),
        ],
      ),
    );
  }

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('テーマを選択'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('ライト'),
              value: ThemeMode.light,
              groupValue: ThemeMode.system,
              onChanged: (value) {
                Navigator.pop(context);
                _showSnackBar(context, 'テーマ切り替え機能は今後実装予定です');
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('ダーク'),
              value: ThemeMode.dark,
              groupValue: ThemeMode.system,
              onChanged: (value) {
                Navigator.pop(context);
                _showSnackBar(context, 'テーマ切り替え機能は今後実装予定です');
              },
            ),
            RadioListTile<ThemeMode>(
              title: const Text('システム設定に従う'),
              value: ThemeMode.system,
              groupValue: ThemeMode.system,
              onChanged: (value) {
                Navigator.pop(context);
                _showSnackBar(context, 'テーマ切り替え機能は今後実装予定です');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('キャッシュをクリア'),
        content: const Text('すべてのキャッシュデータを削除しますか？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar(context, 'キャッシュクリア機能は今後実装予定です');
            },
            child: const Text('クリア'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
