import 'dart:io';
import 'package:path/path.dart' as p;

/// ファイル操作のユーティリティクラス
class FileUtils {
  /// ファイルが存在するか確認
  static Future<bool> fileExists(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// ディレクトリが存在するか確認
  static Future<bool> directoryExists(String path) async {
    try {
      final directory = Directory(path);
      return await directory.exists();
    } catch (e) {
      return false;
    }
  }

  /// ファイル拡張子を取得
  static String getFileExtension(String path) {
    return p.extension(path).toLowerCase();
  }

  /// ファイル名（拡張子なし）を取得
  static String getFileNameWithoutExtension(String path) {
    return p.basenameWithoutExtension(path);
  }

  /// ファイル名を取得
  static String getFileName(String path) {
    return p.basename(path);
  }

  /// ディレクトリパスを取得
  static String getDirectoryPath(String path) {
    return p.dirname(path);
  }

  /// パスを結合
  static String joinPaths(String part1, String part2) {
    return p.join(part1, part2);
  }

  /// 音楽ファイルの拡張子かチェック
  static bool isMusicFile(String path) {
    final extension = getFileExtension(path);
    const musicExtensions = [
      '.mp3',
      '.m4a',
      '.aac',
      '.flac',
      '.wav',
      '.ogg',
      '.wma',
    ];
    return musicExtensions.contains(extension);
  }

  /// LRCファイルのパスを生成
  static String getLrcPath(String musicFilePath) {
    return p.join(
      p.dirname(musicFilePath),
      '${p.basenameWithoutExtension(musicFilePath)}.lrc',
    );
  }

  /// テキストファイルのパスを生成
  static String getTxtPath(String musicFilePath) {
    return p.join(
      p.dirname(musicFilePath),
      '${p.basenameWithoutExtension(musicFilePath)}.txt',
    );
  }
}
