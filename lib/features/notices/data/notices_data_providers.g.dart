// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Dio wired to the in-app mock backend. Kept alive so the mock's
/// in-memory read flags live as long as the app does.

@ProviderFor(noticesDio)
final noticesDioProvider = NoticesDioProvider._();

/// Dio wired to the in-app mock backend. Kept alive so the mock's
/// in-memory read flags live as long as the app does.

final class NoticesDioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Dio wired to the in-app mock backend. Kept alive so the mock's
  /// in-memory read flags live as long as the app does.
  NoticesDioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesDioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesDioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return noticesDio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$noticesDioHash() => r'c4afc18ba5a19c1909e2a3c5cee95163df757edd';

@ProviderFor(noticesRepositoryImpl)
final noticesRepositoryImplProvider = NoticesRepositoryImplProvider._();

final class NoticesRepositoryImplProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  NoticesRepositoryImplProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryImplProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryImplHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepositoryImpl(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryImplHash() =>
    r'2affc09b648d06613f694ec508003968a7e2680e';
