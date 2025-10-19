import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import '../entities/song.dart';

/// ロック画面・通知領域でのメディアコントロールを管理するハンドラー
class MusicAudioHandler extends BaseAudioHandler {
  final AudioPlayer _player;

  // コールバック関数
  Function()? onPlay;
  Function()? onPause;
  Function()? onSkipToNext;
  Function()? onSkipToPrevious;
  Function(Duration)? onSeek;

  MusicAudioHandler(this._player) {
    // プレイヤーの状態変化を監視（playbackEventStreamのみ）
    _player.playbackEventStream.listen((event) => _updatePlaybackState());
  }

  /// 現在の曲を設定
  void setCurrentSong(Song? song) {
    if (song == null) {
      print('🔒 ロック画面: 曲情報をクリア');
      mediaItem.add(null);
      return;
    }

    print('🔒 ロック画面: 曲情報を設定');
    print('  タイトル: ${song.title}');
    print('  アーティスト: ${song.artist}');
    print('  アルバム: ${song.album}');
    print('  再生時間: ${song.duration.inSeconds}秒');
    print('  アルバムアートURI: ${song.albumArtUri}');

    // artUri は有効なスキームのときのみ設定
    Uri? art;
    final artStr = song.albumArtUri;
    if (artStr != null && artStr.isNotEmpty) {
      if (artStr.startsWith('http://') ||
          artStr.startsWith('https://') ||
          artStr.startsWith('content://')) {
        art = Uri.parse(artStr);
      } else if (artStr.startsWith('/')) {
        art = Uri.file(artStr);
      }
    }

    final item = MediaItem(
      id: song.id.toString(),
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration,
      artUri: art,
    );

    mediaItem.add(item);
    print('✅ ロック画面: MediaItemを設定しました');

    // 状態も更新
    _updatePlaybackState();
  }

  /// 再生状態を更新
  void _updatePlaybackState() {
    final playing = _player.playing;
    final processingState = _player.processingState;

    // 状態が変化した時のみログ出力
    final oldState = playbackState.value;
    if (oldState.playing != playing ||
        oldState.processingState != _mapProcessingState(processingState)) {
      print('🔒 ロック画面状態更新: playing=$playing, processingState=$processingState');
    }

    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 2],
      processingState: _mapProcessingState(processingState),
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
    ));
  }

  /// 再生状態を更新（パブリックメソッド）
  void updatePlaybackState() {
    _updatePlaybackState();
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }

  @override
  Future<void> play() async {
    print('🔒 ロック画面: 再生ボタンがタップされました');
    onPlay?.call();
  }

  @override
  Future<void> pause() async {
    print('🔒 ロック画面: 一時停止ボタンがタップされました');
    onPause?.call();
  }

  @override
  Future<void> skipToNext() async {
    print('🔒 ロック画面: 次の曲ボタンがタップされました');
    onSkipToNext?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    print('🔒 ロック画面: 前の曲ボタンがタップされました');
    onSkipToPrevious?.call();
  }

  @override
  Future<void> seek(Duration position) async {
    print('🔒 ロック画面: シーク操作が実行されました: ${position.inSeconds}秒');
    onSeek?.call(position);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }
}
