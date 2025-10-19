import 'dart:io';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';

/// メタデータ取得ユーティリティ
class MetadataUtils {
  static final OnAudioQuery _audioQuery = OnAudioQuery();

  /// 曲IDからアルバムアートのURIを取得
  static Future<String?> getAlbumArtUri(int audioId) async {
    try {
      // クエリアートワークを取得
      final artwork = await _audioQuery.queryArtwork(
        audioId,
        ArtworkType.AUDIO,
        format: ArtworkFormat.JPEG,
        size: 500,
      );

      if (artwork != null && artwork.isNotEmpty) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/artwork_$audioId.jpg');
        await file.writeAsBytes(artwork, flush: true);
        return file.path;
      }
      return null;
    } catch (e) {
      print('⚠️ アルバムアート取得エラー: $audioId, エラー: $e');
      return null;
    }
  }
}
