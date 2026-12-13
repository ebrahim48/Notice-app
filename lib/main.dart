import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notices/data/notices_data_providers.dart';
import 'features/notices/domain/repositories/notices_repository.dart';

/// Composition root: the only place that wires the data layer to the
/// domain contract the screens use.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      child: ProviderScope(
        // Riverpod 3 retries failed providers by default. A failed load
        // must show the error state and wait for the user's Retry instead.
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticesRepositoryProvider.overrideWith(
            (ref) => ref.watch(noticesRepositoryImplProvider),
          ),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
