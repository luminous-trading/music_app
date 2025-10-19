import 'package:equatable/equatable.dart';

/// 曲のエンティティ
class Song extends Equatable {
  final int id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final String filePath;
  final String? albumArtUri;
  final int? year;
  final int? trackNumber;
  final bool isFavorite;
  final int playCount;
  final DateTime? lastPlayedAt;
  final DateTime addedAt;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.filePath,
    this.albumArtUri,
    this.year,
    this.trackNumber,
    this.isFavorite = false,
    this.playCount = 0,
    this.lastPlayedAt,
    required this.addedAt,
  });

  Song copyWith({
    int? id,
    String? title,
    String? artist,
    String? album,
    Duration? duration,
    String? filePath,
    String? albumArtUri,
    int? year,
    int? trackNumber,
    bool? isFavorite,
    int? playCount,
    DateTime? lastPlayedAt,
    DateTime? addedAt,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      filePath: filePath ?? this.filePath,
      albumArtUri: albumArtUri ?? this.albumArtUri,
      year: year ?? this.year,
      trackNumber: trackNumber ?? this.trackNumber,
      isFavorite: isFavorite ?? this.isFavorite,
      playCount: playCount ?? this.playCount,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        artist,
        album,
        duration,
        filePath,
        albumArtUri,
        year,
        trackNumber,
        isFavorite,
        playCount,
        lastPlayedAt,
        addedAt,
      ];
}
