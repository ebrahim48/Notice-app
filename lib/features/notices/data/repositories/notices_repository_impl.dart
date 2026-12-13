import 'package:dio/dio.dart';

import '../../domain/entities/notice.dart';
import '../../domain/failures/notices_failure.dart';
import '../../domain/repositories/notices_repository.dart';
import '../datasources/notices_remote_data_source.dart';
import '../datasources/read_state_local_data_source.dart';
import '../dtos/notice_dto.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl({
    required NoticesRemoteDataSource remote,
    required ReadStateLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final NoticesRemoteDataSource _remote;
  final ReadStateLocalDataSource _local;

  @override
  Future<NoticesFeed> fetchNotices({bool unreadOnly = false}) =>
      _guard(() async {
        final response = await _remote.getNotices(unreadOnly: unreadOnly);
        // Locally saved flags win: the mock server forgets them on restart.
        final saved = _local.readFlags();
        final notices = [
          for (final dto in response.notices)
            dto.toDomain(isReadOverride: saved[dto.id]),
        ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

        return NoticesFeed(
          serverTime: response.serverTime,
          notices: unreadOnly
              ? notices.where((n) => !n.isRead).toList()
              : notices,
        );
      });

  @override
  Future<void> markAsRead(String id) => _guard(() async {
    await _remote.markRead(id);
    await _local.saveReadFlags({id: true});
  });

  @override
  Future<void> markAsUnread(String id) => _guard(() async {
    await _remote.markUnread(id);
    await _local.saveReadFlags({id: false});
  });

  @override
  Future<int> markAllAsRead(Iterable<String> ids) => _guard(() async {
    final updated = await _remote.markAllRead();
    await _local.saveReadFlags({for (final id in ids) id: true});
    return updated;
  });

  /// Turns any transport or parsing error into a [NoticesFailure].
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NetworkFailure(),
        _ => const ServerFailure(),
      };
    } on NoticesFailure {
      rethrow;
    } on Object {
      throw const ServerFailure();
    }
  }
}
