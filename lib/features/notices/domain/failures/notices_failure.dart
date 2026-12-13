/// Why a notices call failed, in words the UI can turn into a kind message.
///
/// The data layer maps every transport error to one of these, so screens
/// never see (or show) a raw exception.
sealed class NoticesFailure implements Exception {
  const NoticesFailure();
}

/// No connection, or the request never reached the server.
final class NetworkFailure extends NoticesFailure {
  const NetworkFailure();
}

/// The server answered with an error, or with something unexpected.
final class ServerFailure extends NoticesFailure {
  const ServerFailure();
}
