import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/network/connectivity_interceptor.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/repositories/notices_repository.dart';
import 'datasources/notices_remote_data_source.dart';
import 'datasources/read_state_local_data_source.dart';
import 'mock/mock_notices_adapter.dart';
import 'repositories/notices_repository_impl.dart';

part 'notices_data_providers.g.dart';

const _mockSeedAsset = 'assets/mock/notices.json';

/// Dio wired to the in-app mock backend. Kept alive so the mock's
/// in-memory read flags live as long as the app does.
@Riverpod(keepAlive: true)
Dio noticesDio(Ref ref) {
  final switches = ref.read(debugSwitchesProvider.notifier);
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'))
    ..httpClientAdapter = MockNoticesAdapter(
      loadSeed: () => rootBundle.loadString(_mockSeedAsset),
      failNextLoad: switches.consumeFailNextLoad,
      failNextSave: switches.consumeFailNextSave,
      emptyNextLoad: switches.consumeEmptyNextLoad,
    )
    ..interceptors.add(ConnectivityInterceptor());
  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepositoryImpl(Ref ref) {
  return NoticesRepositoryImpl(
    remote: NoticesRemoteDataSource(ref.watch(noticesDioProvider)),
    local: ReadStateLocalDataSource(ref.watch(sharedPreferencesProvider)),
  );
}
