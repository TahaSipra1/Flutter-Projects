import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/network/dio_client.dart';
import '../core/network/sse_client.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/campaign_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/campaign_service.dart';
import '../services/content_service.dart';
import '../services/generation_service.dart';
import '../services/history_service.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(secureStorageProvider));
});

final dioClientProvider = Provider<DioClient>((ref) {
  final authService = ref.watch(authServiceProvider);
  return DioClient(readToken: authService.getToken);
});

final sseClientProvider = Provider<SseClient>((ref) {
  return SseClient(ref.watch(dioClientProvider));
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref.watch(dioClientProvider));
});

final campaignServiceProvider = Provider<CampaignService>((ref) {
  return CampaignService(ref.watch(apiServiceProvider));
});

final generationServiceProvider = Provider<GenerationService>((ref) {
  return GenerationService(ref.watch(sseClientProvider));
});

final historyServiceProvider = Provider<HistoryService>((ref) {
  return HistoryService(ref.watch(campaignServiceProvider));
});

final contentServiceProvider = Provider<ContentService>((ref) {
  return ContentService(ref.watch(apiServiceProvider));
});

// Clean Architecture Repositories

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authServiceProvider),
    ref.watch(apiServiceProvider),
  );
});

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  return CampaignRepositoryImpl(
    ref.watch(campaignServiceProvider),
    ref.watch(generationServiceProvider),
    ref.watch(historyServiceProvider),
    ref.watch(contentServiceProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl(
    ref.watch(secureStorageProvider),
    ref.watch(apiServiceProvider),
  );
});
