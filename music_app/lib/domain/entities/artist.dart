import 'package:equatable/equatable.dart';

/// アーティストのエンティティ
class Artist extends Equatable {
  final String name;
  final int songCount;
  final int albumCount;
  final String? artistImageUri;

  const Artist({
    required this.name,
    required this.songCount,
    required this.albumCount,
    this.artistImageUri,
  });

  Artist copyWith({
    String? name,
    int? songCount,
    int? albumCount,
    String? artistImageUri,
  }) {
    return Artist(
      name: name ?? this.name,
      songCount: songCount ?? this.songCount,
      albumCount: albumCount ?? this.albumCount,
      artistImageUri: artistImageUri ?? this.artistImageUri,
    );
  }

  @override
  List<Object?> get props => [
        name,
        songCount,
        albumCount,
        artistImageUri,
      ];
}
