import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/backup_service.dart';
import 'repository_providers.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  final songRepo = ref.watch(songRepositoryProvider);
  final playlistRepo = ref.watch(playlistRepositoryProvider);
  return BackupService(songRepo, playlistRepo);
});
