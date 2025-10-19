import 'package:equatable/equatable.dart';

/// 歌詞のエンティティ
class Lyrics extends Equatable {
  final int songId;
  final String content;
  final bool isTimestamped;
  final Map<Duration, String>? timestamps;
  final String source;

  const Lyrics({
    required this.songId,
    required this.content,
    required this.isTimestamped,
    this.timestamps,
    required this.source,
  });

  Lyrics copyWith({
    int? songId,
    String? content,
    bool? isTimestamped,
    Map<Duration, String>? timestamps,
    String? source,
  }) {
    return Lyrics(
      songId: songId ?? this.songId,
      content: content ?? this.content,
      isTimestamped: isTimestamped ?? this.isTimestamped,
      timestamps: timestamps ?? this.timestamps,
      source: source ?? this.source,
    );
  }

  @override
  List<Object?> get props => [
        songId,
        content,
        isTimestamped,
        timestamps,
        source,
      ];
}
