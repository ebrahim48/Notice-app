import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_switches.freezed.dart';
part 'debug_switches.g.dart';

/// One-shot switches that make the mock API misbehave on purpose.
///
/// The mock API never fails at random. A reviewer flips one of these to
/// show the error state, the empty state or the rollback on demand.
@freezed
abstract class DebugSwitchesState with _$DebugSwitchesState {
  const factory DebugSwitchesState({
    @Default(false) bool failNextLoad,
    @Default(false) bool failNextSave,
    @Default(false) bool emptyNextLoad,
  }) = _DebugSwitchesState;
}

@Riverpod(keepAlive: true)
class DebugSwitches extends _$DebugSwitches {
  @override
  DebugSwitchesState build() => const DebugSwitchesState();

  void setFailNextLoad(bool value) =>
      state = state.copyWith(failNextLoad: value);

  void setFailNextSave(bool value) =>
      state = state.copyWith(failNextSave: value);

  void setEmptyNextLoad(bool value) =>
      state = state.copyWith(emptyNextLoad: value);

  /// Returns `true` once if the next load should fail, then resets.
  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  /// Returns `true` once if the next save should fail, then resets.
  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }

  /// Returns `true` once if the next load should be empty, then resets.
  bool consumeEmptyNextLoad() {
    if (!state.emptyNextLoad) return false;
    state = state.copyWith(emptyNextLoad: false);
    return true;
  }
}
