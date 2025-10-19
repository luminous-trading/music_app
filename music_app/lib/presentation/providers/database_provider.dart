import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../data/datasources/local/database/app_database.dart';

/// データベースのProvider
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// OnAudioQueryのProvider
final audioQueryProvider = Provider<OnAudioQuery>((ref) {
  return OnAudioQuery();
});
