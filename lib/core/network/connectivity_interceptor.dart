import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

/// Answers `true` when the device has a network connection.
typedef OnlineCheck = Future<bool> Function();

/// Default [OnlineCheck] backed by `connectivity_plus`.
Future<bool> deviceIsOnline() async {
  final results = await Connectivity().checkConnectivity();
  return results.any((r) => r != ConnectivityResult.none);
}

/// Rejects every request with a connection error while the device is offline.
///
/// The API is mocked inside the app, so without this check it would keep
/// answering in airplane mode. With it, turning the internet off behaves
/// like a real backend: loads show the error state and saves roll back.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({OnlineCheck? isOnline})
    : _isOnline = isOnline ?? deviceIsOnline;

  final OnlineCheck _isOnline;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _isOnline()) {
      handler.next(options);
      return;
    }
    handler.reject(
      DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline',
      ),
    );
  }
}
