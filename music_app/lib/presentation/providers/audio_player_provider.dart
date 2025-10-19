import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../../domain/entities/song.dart';
import '../../domain/services/audio_player_service.dart'
    show AudioPlayerService, RepeatMode;

/// オーディオプレイヤーサービスのProvider
final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();

  // Providerが破棄されたときにリソースを解放
  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// 現在の再生曲
final currentSongProvider = StreamProvider<Song?>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);

  // 再生状態が変わるたびに現在の曲を通知
  return service.playerStateStream.map((_) => service.currentSong);
});

/// 再生状態
final playerStateProvider = StreamProvider<PlayerState>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.playerStateStream;
});

/// 再生位置
final positionProvider = StreamProvider<Duration>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.positionStream;
});

/// 曲の長さ
final durationProvider = StreamProvider<Duration?>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.durationStream;
});

/// プレイリスト
final playlistProvider = Provider<List<Song>>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.playlist;
});

/// シャッフル状態
final shuffleStateProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.shuffleStream;
});

/// リピートモード
final repeatModeProvider = StreamProvider<RepeatMode>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.repeatModeStream;
});

/// 再生アクション
class AudioPlayerActions {
  final AudioPlayerService _service;

  AudioPlayerActions(this._service);

  /// 曲を再生
  Future<void> playSong(Song song,
      {List<Song>? playlist, int? startIndex}) async {
    await _service.playSong(song, playlist: playlist, startIndex: startIndex);
  }

  /// プレイリストを再生
  Future<void> playPlaylist(List<Song> songs, {int startIndex = 0}) async {
    await _service.playPlaylist(songs, startIndex: startIndex);
  }

  /// 再生/一時停止のトグル
  Future<void> togglePlayPause() async {
    await _service.togglePlayPause();
  }

  /// 次の曲へ
  Future<void> skipToNext() async {
    await _service.skipToNext();
  }

  /// 前の曲へ
  Future<void> skipToPrevious() async {
    await _service.skipToPrevious();
  }

  /// シーク
  Future<void> seek(Duration position) async {
    await _service.seek(position);
  }

  /// シャッフルを切り替え
  void toggleShuffle() {
    _service.toggleShuffle();
  }

  /// リピートモードを切り替え
  void toggleRepeatMode() {
    _service.toggleRepeatMode();
  }
}

/// 再生アクションのProvider
final audioPlayerActionsProvider = Provider<AudioPlayerActions>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return AudioPlayerActions(service);
});
