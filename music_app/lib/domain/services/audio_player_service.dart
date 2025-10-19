import 'dart:async';
import 'dart:math';
import 'package:just_audio/just_audio.dart';
import 'package:audio_service/audio_service.dart';
import '../entities/song.dart';
import 'audio_handler.dart';

/// リピートモード
enum RepeatMode {
  off, // リピートしない
  all, // 全曲リピート
  one, // 1曲リピート
}

/// 音楽プレイヤーサービス
///
/// just_audioを使用して音楽の再生、一時停止、シーク、プレイリスト管理などを行います
class AudioPlayerService {
  final AudioPlayer _player;
  MusicAudioHandler? _audioHandler;
  bool _lockScreenControlEnabled = true;
  bool _isInitializingAudioService = false; // AudioService初期化中フラグ

  List<Song> _playlist = [];
  List<Song> _originalPlaylist = []; // シャッフル用の元のリスト
  int _currentIndex = 0;
  bool _isLoadingAudioSource = false;
  int _loadRequestId = 0; // 読み込みリクエストID

  // シャッフル・リピート状態
  bool _isShuffled = false;
  RepeatMode _repeatMode = RepeatMode.off;
  final _shuffleController = StreamController<bool>.broadcast();
  final _repeatModeController = StreamController<RepeatMode>.broadcast();

  AudioPlayerService() : _player = AudioPlayer() {
    // 曲終了時の処理
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _onSongCompleted();
      }
    });
  }

  /// ロック画面コントロールの有効/無効を設定
  void setLockScreenControlEnabled(bool enabled) {
    print('🔧 ロック画面コントロール設定を変更: $enabled');
    _lockScreenControlEnabled = enabled;
    // 初期化は明示的にinitialize()を呼んだ時のみ行う
    // ここでは設定のみを保存
  }

  /// ロック画面コントロールが有効かどうか
  bool get isLockScreenControlEnabled => _lockScreenControlEnabled;

  /// ExoPlayerを初期化（無音ファイルを再生してウォームアップ）
  Future<void> initialize() async {
    try {
      print('🎵 AudioPlayerの初期化を開始...');
      // 音量を0に設定
      await _player.setVolume(0.0);
      // 無音ファイルを読み込んで再生
      await _player.setAsset('assets/audio/silence.mp3');
      await _player.play();
      // 再生が完了するまで待つ（0.5秒 + 余裕）
      await Future.delayed(const Duration(milliseconds: 600));
      // 停止して音量を戻す
      await _player.stop();
      await _player.setVolume(1.0);
      print('✅ AudioPlayerの初期化完了（ExoPlayer準備完了）');

      // ロック画面コントロールが有効な場合は初期化
      if (_lockScreenControlEnabled) {
        await _initializeAudioService();
      }
    } catch (e) {
      print('⚠️ AudioPlayerの初期化に失敗（無視します）: $e');
      // エラーが発生しても無視（初期化は必須ではない）
      try {
        await _player.stop();
        await _player.setVolume(1.0);
      } catch (_) {
        // stopに失敗しても無視
      }
    }
  }

  /// Audio Serviceを初期化
  Future<void> _initializeAudioService() async {
    // 既に初期化済みまたは初期化中の場合はスキップ
    if (_audioHandler != null) {
      print('🔒 ロック画面コントロールは既に初期化済み');
      return;
    }

    if (_isInitializingAudioService) {
      print('🔒 ロック画面コントロールは既に初期化中');
      return;
    }

    _isInitializingAudioService = true;

    try {
      print('🔒 ロック画面コントロールを初期化...');

      // audio_service v0.18では、AudioService.stop()を呼ばずに直接init()を呼ぶ
      _audioHandler = await AudioService.init(
        builder: () => MusicAudioHandler(_player),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.example.music_app.channel.audio',
          androidNotificationChannelName: 'Music Playback',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
        ),
      );

      // nullチェック（初期化が成功したか確認）
      if (_audioHandler == null) {
        throw Exception('AudioHandlerの初期化に失敗しました（nullが返されました）');
      }

      // コールバックを設定
      _audioHandler!.onPlay = () async {
        print('🔒 ロック画面コールバック: 再生');
        await play();
      };
      _audioHandler!.onPause = () async {
        print('🔒 ロック画面コールバック: 一時停止');
        await pause();
      };
      _audioHandler!.onSkipToNext = () async {
        print('🔒 ロック画面コールバック: 次の曲');
        await skipToNext();
      };
      _audioHandler!.onSkipToPrevious = () async {
        print('🔒 ロック画面コールバック: 前の曲');
        await skipToPrevious();
      };
      _audioHandler!.onSeek = (position) async {
        print('🔒 ロック画面コールバック: シーク ${position.inSeconds}秒');
        await seek(position);
      };

      print('✅ ロック画面コントロール初期化完了');
    } catch (e, stackTrace) {
      print('⚠️ ロック画面コントロールの初期化に失敗: $e');
      print('スタックトレース: $stackTrace');

      // エラーが発生した場合は_audioHandlerをnullに戻す
      _audioHandler = null;

      // 一時的なエラーの可能性があるため、_lockScreenControlEnabledはfalseにしない
      // （ユーザーが設定で無効にした場合のみfalseにする）
      print('⚠️ ロック画面コントロールは無効のままです（再試行は手動で行ってください）');
    } finally {
      _isInitializingAudioService = false;
    }
  }

  // ======= ゲッター =======

  /// 現在の再生状態
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  /// 現在の再生位置
  Stream<Duration> get positionStream => _player.positionStream;

  /// 現在のバッファリング状態
  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;

  /// 現在の再生時間
  Stream<Duration?> get durationStream => _player.durationStream;

  /// プレイリスト
  List<Song> get playlist => _playlist;

  /// 現在のインデックス
  int get currentIndex => _currentIndex;

  /// 現在の曲
  Song? get currentSong =>
      _playlist.isNotEmpty && _currentIndex < _playlist.length
          ? _playlist[_currentIndex]
          : null;

  /// シャッフル状態
  bool get isShuffled => _isShuffled;
  Stream<bool> get shuffleStream => _shuffleController.stream;

  /// リピートモード
  RepeatMode get repeatMode => _repeatMode;
  Stream<RepeatMode> get repeatModeStream => _repeatModeController.stream;

  /// 再生中かどうか
  bool get isPlaying => _player.playing;

  /// ループモード
  LoopMode get loopMode => _player.loopMode;

  /// シャッフルモード
  bool get shuffleModeEnabled => _player.shuffleModeEnabled;

  // ======= メソッド =======

  /// 曲を再生
  ///
  /// [song] 再生する曲
  /// [playlist] プレイリスト全体（省略時は1曲のみ再生）
  /// [startIndex] 開始位置（省略時は0）
  Future<void> playSong(Song song,
      {List<Song>? playlist, int? startIndex}) async {
    final newPlaylist = playlist ?? [song];

    // 新しいプレイリストを設定
    _originalPlaylist = List.from(newPlaylist);

    // シャッフルがONの場合はシャッフルする
    if (_isShuffled) {
      _playlist = List.from(newPlaylist);
      _playlist.shuffle(Random());
      // 指定された曲を先頭に移動
      _playlist.remove(song);
      _playlist.insert(0, song);
      _currentIndex = 0;
    } else {
      _playlist = List.from(newPlaylist);
      _currentIndex = startIndex ?? _playlist.indexOf(song);
      if (_currentIndex == -1) {
        _currentIndex = 0;
      }
    }

    await _loadAndPlay(_playlist[_currentIndex]);
  }

  /// プレイリストを設定して再生
  Future<void> playPlaylist(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;

    // 新しいプレイリストを設定
    _originalPlaylist = List.from(songs);

    // シャッフルがONの場合はシャッフルする
    if (_isShuffled) {
      _playlist = List.from(songs);
      final startSong = songs[startIndex.clamp(0, songs.length - 1)];
      _playlist.shuffle(Random());
      // 指定された曲を先頭に移動
      _playlist.remove(startSong);
      _playlist.insert(0, startSong);
      _currentIndex = 0;
    } else {
      _playlist = List.from(songs);
      _currentIndex = startIndex.clamp(0, songs.length - 1);
    }

    await _loadAndPlay(_playlist[_currentIndex]);
  }

  /// 曲を読み込んで再生
  Future<void> _loadAndPlay(Song song) async {
    // 新しいリクエストIDを生成
    final currentRequestId = ++_loadRequestId;
    print('📝 新しい読み込みリクエスト[$currentRequestId]: ${song.title}');

    if (_isLoadingAudioSource) {
      print('⚠️ 既に読み込み中です。前の処理をキャンセルします。');
      // 前の処理が完了するまで少し待つ
      await Future.delayed(const Duration(milliseconds: 100));
    }

    _isLoadingAudioSource = true;

    try {
      print('再生を試行: ${song.title}');
      print('ファイルパス: ${song.filePath}');

      // URIを解析して適切な方法で設定
      Uri uri;
      if (song.filePath.startsWith('content://')) {
        // Content URI (Android)
        uri = Uri.parse(song.filePath);
        print('Content URIとして処理: $uri');
      } else if (song.filePath.startsWith('/')) {
        // 通常のファイルパス
        uri = Uri.file(song.filePath);
        print('ファイルパスとして処理: $uri');
      } else if (song.filePath.startsWith('file://')) {
        // File URI
        uri = Uri.parse(song.filePath);
        print('File URIとして処理: $uri');
      } else {
        // その他のケース（URLなど）
        uri = Uri.parse(song.filePath);
        print('URLとして処理: $uri');
      }

      // AudioSourceを使用してURIを設定（完了を待つ）
      final duration = await _player
          .setAudioSource(
        AudioSource.uri(uri),
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          if (_loadRequestId == currentRequestId) {
            _isLoadingAudioSource = false;
          }
          throw Exception('音源の読み込みがタイムアウトしました');
        },
      );

      // 読み込み完了後、リクエストがキャンセルされていないか確認
      if (_loadRequestId != currentRequestId) {
        print('⚠️ リクエスト[$currentRequestId]がキャンセルされました（読み込み完了後）');
        return;
      }

      if (duration == null) {
        if (_loadRequestId == currentRequestId) {
          _isLoadingAudioSource = false;
        }
        throw Exception('音源の読み込みに失敗しました');
      }

      print('音源読み込み完了[$currentRequestId]: ${duration.inSeconds}秒');

      // フラグをリセット（再生開始前）
      if (_loadRequestId == currentRequestId) {
        _isLoadingAudioSource = false;
      }

      // ロック画面コントロールに曲情報を設定（再生前）
      print('🔒 曲情報をロック画面に設定中...');
      if (_audioHandler != null) {
        _audioHandler!.setCurrentSong(song);
      } else {
        print('⚠️ _audioHandlerがnullです');
        // ロック画面コントロールが有効だが_audioHandlerがnullの場合、再初期化を試みる
        if (_lockScreenControlEnabled && !_isInitializingAudioService) {
          print('🔄 ロック画面コントロールの再初期化を試みます...');
          await _initializeAudioService();
          // 再初期化後に曲情報を設定
          if (_audioHandler != null) {
            _audioHandler!.setCurrentSong(song);
            print('✅ 再初期化後に曲情報を設定しました');
          } else {
            print('⚠️ 再初期化に失敗しました');
          }
        }
      }

      // 再生を開始
      print('▶️ 再生を開始します...');
      await _player.play();
      print('▶️ play()呼び出し完了');

      // 再生開始を確認（processingStateが ready になるまで待つ）
      var retryCount = 0;
      while (retryCount < 10) {
        await Future.delayed(const Duration(milliseconds: 100));

        if (_player.processingState == ProcessingState.ready ||
            _player.processingState == ProcessingState.buffering) {
          // 再生準備完了
          print('✅ 再生開始[$currentRequestId]: ${song.title}');
          print('   processingState: ${_player.processingState}');
          return; // 成功
        }

        retryCount++;
      }

      // タイムアウト（1秒経過しても ready にならない）
      print('⚠️ 再生状態確認タイムアウト');
      print('  playing: ${_player.playing}');
      print('  processingState: ${_player.processingState}');
      print('  position: ${_player.position}');

      // タイムアウトしても processingState が idle や completed でなければ成功とみなす
      if (_player.processingState != ProcessingState.idle &&
          _player.processingState != ProcessingState.completed) {
        print('✅ 再生開始[$currentRequestId]: ${song.title}（タイムアウトだが状態は正常）');
      } else {
        throw Exception('再生の開始に失敗しました');
      }
    } catch (e) {
      // 現在のリクエストの場合のみフラグをリセットとエラーログ出力
      if (_loadRequestId == currentRequestId) {
        _isLoadingAudioSource = false;
        print('❌ 曲の再生に失敗しました[$currentRequestId]: $e');
        print('ファイルパス: ${song.filePath}');
        rethrow;
      } else {
        // キャンセルされたリクエストの場合はログのみ
        print('ℹ️ リクエスト[$currentRequestId]はキャンセル済み（エラー無視）');
      }
    }
  }

  /// 再生/一時停止のトグル
  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  /// 一時停止
  Future<void> pause() async {
    print('🎵 AudioPlayerService: 一時停止');
    await _player.pause();
    // ロック画面の状態を更新
    _audioHandler?.updatePlaybackState();
  }

  /// 再生
  Future<void> play() async {
    print('🎵 AudioPlayerService: 再生');
    await _player.play();
    // ロック画面の状態を更新
    _audioHandler?.updatePlaybackState();
  }

  /// 停止
  Future<void> stop() async {
    await _player.stop();
  }

  /// シーク
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// 次の曲へ
  Future<void> skipToNext() async {
    print('🎵 AudioPlayerService: 次の曲へ');
    if (_currentIndex < _playlist.length - 1) {
      _currentIndex++;
      await _loadAndPlay(_playlist[_currentIndex]);
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = 0;
      await _loadAndPlay(_playlist[_currentIndex]);
    }
    // ロック画面の状態を更新
    _audioHandler?.updatePlaybackState();
  }

  /// 前の曲へ
  Future<void> skipToPrevious() async {
    print('🎵 AudioPlayerService: 前の曲へ');
    // 再生開始から3秒以上経過している場合は曲の最初に戻る
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
    } else if (_currentIndex > 0) {
      _currentIndex--;
      await _loadAndPlay(_playlist[_currentIndex]);
    } else if (_repeatMode == RepeatMode.all) {
      _currentIndex = _playlist.length - 1;
      await _loadAndPlay(_playlist[_currentIndex]);
    }
    // ロック画面の状態を更新
    _audioHandler?.updatePlaybackState();
  }

  /// ループモードを設定
  Future<void> setLoopMode(LoopMode mode) async {
    await _player.setLoopMode(mode);
  }

  /// シャッフルモードを切り替え
  void toggleShuffle() {
    // プレイリストが空の場合は何もしない
    if (_playlist.isEmpty) return;

    if (_isShuffled) {
      // シャッフル解除：元の順序に戻す
      _playlist = List.from(_originalPlaylist);
      final currentSongEntity = currentSong;
      if (currentSongEntity != null) {
        _currentIndex =
            _originalPlaylist.indexWhere((s) => s.id == currentSongEntity.id);
        if (_currentIndex == -1) _currentIndex = 0;
      } else {
        _currentIndex = 0;
      }
      _isShuffled = false;
      print('🔀 シャッフルOFF（プレイリスト内: ${_playlist.length}曲）');
    } else {
      // シャッフル有効化
      _originalPlaylist = List.from(_playlist);
      final currentSongEntity = _playlist[_currentIndex];
      _playlist.shuffle(Random());
      // 現在の曲をリストの先頭に移動
      _playlist.remove(currentSongEntity);
      _playlist.insert(0, currentSongEntity);
      _currentIndex = 0;
      _isShuffled = true;
      print('🔀 シャッフルON（プレイリスト内: ${_playlist.length}曲）');
    }
    _shuffleController.add(_isShuffled);
  }

  /// リピートモードを切り替え
  void toggleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        print('🔁 リピート: 全曲');
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        print('🔂 リピート: 1曲');
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        print('➡️ リピート: OFF');
        break;
    }
    _repeatModeController.add(_repeatMode);
  }

  /// 曲終了時の処理
  void _onSongCompleted() {
    print('曲終了: ${currentSong?.title}');

    switch (_repeatMode) {
      case RepeatMode.one:
        // 同じ曲をリピート
        _loadAndPlay(_playlist[_currentIndex]);
        break;
      case RepeatMode.all:
        // 次の曲へ（最後なら最初に戻る）
        if (_currentIndex < _playlist.length - 1) {
          _currentIndex++;
        } else {
          _currentIndex = 0;
        }
        _loadAndPlay(_playlist[_currentIndex]);
        break;
      case RepeatMode.off:
        // 次の曲があれば再生
        if (_currentIndex < _playlist.length - 1) {
          _currentIndex++;
          _loadAndPlay(_playlist[_currentIndex]);
        }
        break;
    }
  }

  /// リソースを解放
  Future<void> dispose() async {
    await _shuffleController.close();
    await _repeatModeController.close();
    await _player.dispose();
  }
}
