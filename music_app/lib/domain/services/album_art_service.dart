import 'dart:convert';
import 'package:http/http.dart' as http;

/// アルバムアート取得サービス
class AlbumArtService {
  static const String _baseUrl = 'https://itunes.apple.com/search';

  /// iTunes Search APIを使用してアルバムアートURLを取得
  ///
  /// [artist] アーティスト名
  /// [album] アルバム名
  /// [track] 曲名（オプション）
  Future<String?> fetchAlbumArtUrl({
    required String artist,
    required String album,
    String? track,
  }) async {
    try {
      print('🎨 アルバムアート検索開始: $artist - $album');

      // アルバム名が「Other music」の場合、アーティスト写真を検索
      if (album.toLowerCase() == 'other music' ||
          album.toLowerCase() == 'その他の音楽') {
        print('📸 アルバム情報なし、アーティスト写真を検索: $artist');
        return await _searchArtistPhoto(artist: artist);
      }

      // アルバム名から不要な部分を削除（[Disc 1]、[CD1]などの文字列）
      final cleanAlbum = album
          .replaceAll(RegExp(r'\[Disc \d+\]', caseSensitive: false), '')
          .replaceAll(RegExp(r'\[CD\s*\d+\]', caseSensitive: false), '')
          .replaceAll(RegExp(r'\(Disc \d+\)', caseSensitive: false), '')
          .replaceAll(RegExp(r'\(CD\s*\d+\)', caseSensitive: false), '')
          .replaceAll(RegExp(r'\[Japan\]', caseSensitive: false), '')
          .trim();

      print('🧹 クリーンアップ後のアルバム名: $cleanAlbum');

      // 複数の検索戦略を試す
      final queries = [
        '$artist $cleanAlbum', // アーティスト + クリーンなアルバム名
        cleanAlbum, // アルバム名のみ
      ];

      for (final query in queries) {
        print('🔍 検索クエリ: $query');

        final uri = Uri.parse(_baseUrl).replace(
          queryParameters: {
            'term': query,
            'media': 'music',
            'entity': 'album',
            'limit': '5', // 結果を増やして最適なものを選択
            'country': 'JP', // 日本のストアで検索
          },
        );

        print('🌐 リクエストURL: $uri');

        final response = await http.get(uri).timeout(
          const Duration(seconds: 5),
          onTimeout: () {
            print('⏰ タイムアウト: $uri');
            throw Exception('Request timeout');
          },
        );

        print('📥 レスポンスステータス: ${response.statusCode}');

        if (response.statusCode == 200) {
          final data = json.decode(response.body) as Map<String, dynamic>;
          final results = data['results'] as List<dynamic>?;

          print('🔍 検索結果数: ${results?.length ?? 0}');

          if (results != null && results.isNotEmpty) {
            // 最適なマッチを探す（アーティスト名とアルバム名の両方が一致）
            Map<String, dynamic>? bestMatch;
            int bestScore = 0;

            for (final result in results) {
              final resultMap = result as Map<String, dynamic>;
              final resultArtist =
                  (resultMap['artistName'] as String?)?.toLowerCase() ?? '';
              final resultAlbum =
                  (resultMap['collectionName'] as String?)?.toLowerCase() ?? '';

              print('   候補: $resultArtist - $resultAlbum');

              int score = 0;

              // アーティスト名の一致度をチェック
              if (resultArtist == artist.toLowerCase()) {
                score += 100; // 完全一致
              } else if (resultArtist.contains(artist.toLowerCase()) ||
                  artist.toLowerCase().contains(resultArtist)) {
                score += 50; // 部分一致
              }

              // アルバム名の一致度をチェック
              if (resultAlbum == cleanAlbum.toLowerCase()) {
                score += 100; // 完全一致
              } else if (resultAlbum.contains(cleanAlbum.toLowerCase()) ||
                  cleanAlbum.toLowerCase().contains(resultAlbum)) {
                score += 50; // 部分一致
              }

              print('   スコア: $score');

              // より高いスコアの結果を保存
              if (score > bestScore) {
                bestScore = score;
                bestMatch = resultMap;
              }
            }

            // スコアが100点以上の場合のみ使用（アーティスト名またはアルバム名が完全一致している）
            // 100点 = 完全一致(100) 以上
            // より高いスコアの結果を優先
            if (bestMatch != null && bestScore >= 100) {
              final artworkUrl = bestMatch['artworkUrl100'] as String?;
              if (artworkUrl != null) {
                final highResUrl = artworkUrl.replaceAll('100x100', '600x600');
                print('✅ ベストマッチのアルバムアートURL取得成功: $highResUrl (スコア: $bestScore)');
                print(
                    '   アーティスト: ${bestMatch['artistName']}, アルバム: ${bestMatch['collectionName']}');
                return highResUrl;
              }
            } else {
              print('⚠️ 十分な一致度の結果が見つかりませんでした (最高スコア: $bestScore)');
              print('   ※ スコア100点以上が必要（アーティスト名またはアルバム名が完全一致）');
            }
          }
        }
      }

      // アルバムで見つからなかった場合、曲名で再検索
      if (track != null && track.isNotEmpty) {
        print('🔄 曲名で再検索: $track');
        return await _searchByTrack(artist: artist, track: track);
      }

      print('❌ アルバムアートが見つかりませんでした');
      return null;
    } catch (e, stackTrace) {
      print('❌ アルバムアート取得エラー: $e');
      print('スタックトレース: $stackTrace');
      return null;
    }
  }

  /// 曲名で検索してアルバムアートURLを取得
  Future<String?> _searchByTrack({
    required String artist,
    required String track,
  }) async {
    try {
      final query = '$artist $track';
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'term': query,
          'media': 'music',
          'entity': 'song',
          'limit': '5',
          'country': 'JP',
        },
      );

      print('🌐 曲名検索リクエストURL: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⏰ 曲名検索タイムアウト: $uri');
          throw Exception('Request timeout');
        },
      );

      print('📥 曲名検索レスポンスステータス: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>?;

        print('🔍 曲名検索結果数: ${results?.length ?? 0}');

        if (results != null && results.isNotEmpty) {
          // 最適なマッチを探す（アーティスト名と曲名の両方が一致）
          Map<String, dynamic>? bestMatch;
          int bestScore = 0;

          for (final result in results) {
            final resultMap = result as Map<String, dynamic>;
            final resultArtist =
                (resultMap['artistName'] as String?)?.toLowerCase() ?? '';
            final resultTrack =
                (resultMap['trackName'] as String?)?.toLowerCase() ?? '';

            print('   候補: $resultArtist - $resultTrack');

            int score = 0;

            // アーティスト名の一致度をチェック
            if (resultArtist == artist.toLowerCase()) {
              score += 100; // 完全一致
            } else if (resultArtist.contains(artist.toLowerCase()) ||
                artist.toLowerCase().contains(resultArtist)) {
              score += 50; // 部分一致
            }

            // 曲名の一致度をチェック
            if (resultTrack == track.toLowerCase()) {
              score += 100; // 完全一致
            } else if (resultTrack.contains(track.toLowerCase()) ||
                track.toLowerCase().contains(resultTrack)) {
              score += 50; // 部分一致
            }

            print('   スコア: $score');

            // より高いスコアの結果を保存
            if (score > bestScore) {
              bestScore = score;
              bestMatch = resultMap;
            }
          }

          // スコアが100点以上の場合のみ使用
          if (bestMatch != null && bestScore >= 100) {
            final artworkUrl = bestMatch['artworkUrl100'] as String?;
            if (artworkUrl != null) {
              final highResUrl = artworkUrl.replaceAll('100x100', '600x600');
              print(
                  '✅ 曲名検索でベストマッチのアルバムアートURL取得成功: $highResUrl (スコア: $bestScore)');
              return highResUrl;
            }
          } else {
            print('⚠️ 曲名検索でも十分な一致度の結果が見つかりませんでした (最高スコア: $bestScore)');
            print('   ※ スコア100点以上が必要（アーティスト名または曲名が完全一致）');
          }
        }
      }

      print('❌ 曲名検索でもアルバムアートが見つかりませんでした');
      return null;
    } catch (e, stackTrace) {
      print('❌ 曲名検索エラー: $e');
      print('スタックトレース: $stackTrace');
      return null;
    }
  }

  /// アーティスト写真を検索
  Future<String?> _searchArtistPhoto({
    required String artist,
  }) async {
    try {
      final uri = Uri.parse(_baseUrl).replace(
        queryParameters: {
          'term': artist,
          'media': 'music',
          'entity': 'musicArtist',
          'limit': '1',
          'country': 'JP',
        },
      );

      print('🌐 アーティスト写真検索リクエストURL: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('⏰ アーティスト写真検索タイムアウト: $uri');
          throw Exception('Request timeout');
        },
      );

      print('📥 アーティスト写真検索レスポンスステータス: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>?;

        print('🔍 アーティスト写真検索結果数: ${results?.length ?? 0}');

        if (results != null && results.isNotEmpty) {
          // アーティスト写真は artworkUrl100 ではなく、アルバムアートのURLを使用
          // アーティスト検索では直接写真が取得できないため、nullを返す
          print('⚠️ アーティスト写真は直接取得できません。nullを返します。');
          return null;
        }
      }

      print('❌ アーティスト写真が見つかりませんでした');
      return null;
    } catch (e, stackTrace) {
      print('❌ アーティスト写真検索エラー: $e');
      print('スタックトレース: $stackTrace');
      return null;
    }
  }

  /// アルバムアートURLをキャッシュ付きで取得
  ///
  /// 複数回呼び出される可能性があるため、簡易キャッシュを実装
  final Map<String, String?> _cache = {};

  Future<String?> fetchAlbumArtUrlWithCache({
    required String artist,
    required String album,
    String? track,
  }) async {
    final key = '$artist-$album';

    print('💾 キャッシュチェック: $key');

    if (_cache.containsKey(key)) {
      print('✅ キャッシュヒット: ${_cache[key]}');
      return _cache[key];
    }

    print('🔍 キャッシュミス、APIから取得します');

    final url = await fetchAlbumArtUrl(
      artist: artist,
      album: album,
      track: track,
    );

    _cache[key] = url;
    print('💾 キャッシュに保存: $key -> $url');
    return url;
  }

  /// キャッシュをクリア
  void clearCache() {
    _cache.clear();
  }
}
