import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice.dart';

part 'notices_repository.g.dart';

/// The contract the presentation layer talks to.
///
/// Every method throws a `NoticesFailure` when it fails.
abstract interface class NoticesRepository {
  /// Loads notices. With [unreadOnly] the server returns only unread ones.
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false});

  /// Marks one notice as read on the server, then remembers it locally.
  Future<void> markAsRead(String id);

  /// Marks one notice as unread on the server, then remembers it locally.
  Future<void> markAsUnread(String id);

  /// Marks every notice as read. [ids] are the notices to remember locally
  /// once the server confirms. Returns how many the server updated.
  Future<int> markAllAsRead(Iterable<String> ids);
}

/// Bound to the real implementation in `main.dart`.
///
/// Declaring the provider here, in the domain layer, is what lets screens
/// depend on [NoticesRepository] without importing the data layer.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError('noticesRepositoryProvider must be overridden');
}
