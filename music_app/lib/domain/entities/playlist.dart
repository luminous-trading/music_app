import 'package:equatable/equatable.dart';

/// プレイリストのエンティティ
class Playlist extends Equatable {
  final int id;
  final String name;
  final String? description;
  final String? coverImagePath;
  final List<int> songIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Playlist({
    required this.id,
    required this.name,
    this.description,
    this.coverImagePath,
    required this.songIds,
    required this.createdAt,
    required this.updatedAt,
  });

  Playlist copyWith({
    int? id,
    String? name,
    String? description,
    String? coverImagePath,
    List<int>? songIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      songIds: songIds ?? this.songIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        coverImagePath,
        songIds,
        createdAt,
        updatedAt,
      ];
}
