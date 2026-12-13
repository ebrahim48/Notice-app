// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the notice list and every change to its read flags.
///
/// Saves are optimistic: the UI changes first, the server is told second,
/// and only the notices that failed are put back. Methods that save return
/// `true` on success, so the screen can offer Retry when they return false.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Owns the notice list and every change to its read flags.
///
/// Saves are optimistic: the UI changes first, the server is told second,
/// and only the notices that failed are put back. Methods that save return
/// `true` on success, so the screen can offer Retry when they return false.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Owns the notice list and every change to its read flags.
  ///
  /// Saves are optimistic: the UI changes first, the server is told second,
  /// and only the notices that failed are put back. Methods that save return
  /// `true` on success, so the screen can offer Retry when they return false.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'1c0f8921948de32d41d0529e8496387e72374231';

/// Owns the notice list and every change to its read flags.
///
/// Saves are optimistic: the UI changes first, the server is told second,
/// and only the notices that failed are put back. Methods that save return
/// `true` on success, so the screen can offer Retry when they return false.

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
