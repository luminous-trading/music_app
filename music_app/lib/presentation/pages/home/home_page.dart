import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../songs/songs_page.dart';
import '../artists/artists_page.dart';
import '../albums/albums_page.dart';
import '../playlists/playlists_page.dart';
import '../settings/settings_page.dart';
import '../../widgets/player/mini_player.dart';
import '../../providers/audio_player_provider.dart';
import '../../../core/utils/preferences_utils.dart';

/// ホーム画面（ボトムナビゲーション）
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _selectedIndex = 0;
  bool _initialized = false; // 初期化フラグ

  final List<Widget> _pages = [
    const SongsPage(),
    const ArtistsPage(),
    const AlbumsPage(),
    const PlaylistsPage(),
    const SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// アプリケーションを初期化
  Future<void> _initializeApp() async {
    if (_initialized) {
      print('⚠️ 既に初期化済みです');
      return;
    }
    _initialized = true;

    try {
      print('🚀 アプリ初期化開始...');

      // 設定を読み込んでAudioPlayerServiceに反映
      final lockScreenEnabled =
          await PreferencesUtils.getLockScreenControlEnabled();
      print('🔧 ロック画面コントロール設定: $lockScreenEnabled');

      final audioService = ref.read(audioPlayerServiceProvider);
      audioService.setLockScreenControlEnabled(lockScreenEnabled);

      // AudioPlayerを初期化
      await audioService.initialize();
      print('✅ アプリ初期化完了');
    } catch (e) {
      print('⚠️ 初期化エラー: $e');
      _initialized = false; // エラー時はリセット
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ミニプレイヤー
          const MiniPlayer(),
          // ナビゲーションバー
          NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.music_note),
                label: '曲',
              ),
              NavigationDestination(
                icon: Icon(Icons.person),
                label: 'アーティスト',
              ),
              NavigationDestination(
                icon: Icon(Icons.album),
                label: 'アルバム',
              ),
              NavigationDestination(
                icon: Icon(Icons.playlist_play),
                label: 'プレイリスト',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings),
                label: '設定',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
