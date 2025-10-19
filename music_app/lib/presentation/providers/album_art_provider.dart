import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/album_art_service.dart';

/// アルバムアートサービスのプロバイダー
final albumArtServiceProvider = Provider<AlbumArtService>((ref) {
  return AlbumArtService();
});

/// アルバムアート検索用のパラメータクラス
class AlbumArtParams {
  final String artist;
  final String album;
  final String? track;

  const AlbumArtParams({
    required this.artist,
    required this.album,
    this.track,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlbumArtParams &&
          runtimeType == other.runtimeType &&
          artist == other.artist &&
          album == other.album &&
          track == other.track;

  @override
  int get hashCode => artist.hashCode ^ album.hashCode ^ (track?.hashCode ?? 0);

  @override
  String toString() => 'AlbumArtParams($artist, $album, $track)';
}

/// 特定の曲のアルバムアートURLを取得するプロバイダー
/// autoDisposeを削除してキャッシュを保持
final albumArtUrlProvider = FutureProvider.family<String?, AlbumArtParams>(
  (ref, params) async {
    print('📱 プロバイダー: アルバムアート取得開始');
    print('   params: $params');

    final service = ref.watch(albumArtServiceProvider);

    try {
      final result = await service.fetchAlbumArtUrlWithCache(
        artist: params.artist,
        album: params.album,
        track: params.track,
      );

      print('📱 プロバイダー: 結果 = $result');
      return result;
    } catch (e, stackTrace) {
      print('❌ プロバイダーエラー: $e');
      print('スタックトレース: $stackTrace');
      // エラーが発生した場合はnullを返す（ローカルアルバムアートにフォールバック）
      return null;
    }
  },
);
