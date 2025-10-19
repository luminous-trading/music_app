import 'package:equatable/equatable.dart';

/// アルバムのエンティティ
class Album extends Equatable {
  final String name;
  final String artist;
  final int songCount;
  final int? year;
  final String? albumArtUri;

  const Album({
    required this.name,
    required this.artist,
    required this.songCount,
    this.year,
    this.albumArtUri,
  });

  Album copyWith({
    String? name,
    String? artist,
    int? songCount,
    int? year,
    String? albumArtUri,
  }) {
    return Album(
      name: name ?? this.name,
      artist: artist ?? this.artist,
      songCount: songCount ?? this.songCount,
      year: year ?? this.year,
      albumArtUri: albumArtUri ?? this.albumArtUri,
    );
  }

  @override
  List<Object?> get props => [
        name,
        artist,
        songCount,
        year,
        albumArtUri,
      ];
}
