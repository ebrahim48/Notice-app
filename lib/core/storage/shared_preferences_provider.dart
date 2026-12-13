import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The app-wide [SharedPreferences] instance.
///
/// It is created once in `main()` (it needs an `await`) and injected with
/// `overrideWithValue`, so every reader can stay synchronous.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
}
