import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/repositories/notices_repository.dart';

part 'notices_controller.freezed.dart';
part 'notices_controller.g.dart';

@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    required DateTime serverTime,
    required List<Notice> notices,

    /// Notices with a save in flight. A second tap on one is ignored.
    @Default(<String>{}) Set<String> pendingIds,

    /// True while "Mark all read" is in flight.
    @Default(false) bool markingAll,
  }) = _NoticesState;

  int get unreadCount => notices.where((n) => !n.isRead).length;
}

/// Owns the notice list and every change to its read flags.
///
/// Saves are optimistic: the UI changes first, the server is told second,
/// and only the notices that failed are put back. Methods that save return
/// `true` on success, so the screen can offer Retry when they return false.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticesState> build() => _load();

  Future<NoticesState> _load() async {
    final feed = await ref.read(noticesRepositoryProvider).fetchNotices();
    return NoticesState(serverTime: feed.serverTime, notices: feed.notices);
  }

  /// From the error state: show skeletons again and load from scratch.
  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  /// Pull to refresh. Keeps the current list on screen while loading.
  /// Returns false if it failed while a list was already showing.
  Future<bool> refresh() async {
    try {
      final fresh = await _load();
      final current = state.value;
      // A save that is still in flight keeps its optimistic flag.
      final pending = current?.pendingIds ?? const <String>{};
      final optimistic = {
        for (final n in current?.notices ?? const <Notice>[])
          if (pending.contains(n.id)) n.id: n.isRead,
      };
      state = AsyncData(
        fresh.copyWith(
          pendingIds: pending,
          markingAll: current?.markingAll ?? false,
          notices: [
            for (final n in fresh.notices)
              optimistic.containsKey(n.id)
                  ? n.copyWith(isRead: optimistic[n.id]!)
                  : n,
          ],
        ),
      );
      return true;
    } on Object catch (error, stack) {
      if (state.hasValue) return false;
      state = AsyncError(error, stack);
      return false;
    }
  }

  /// Opening a notice marks it read at once.
  Future<bool> markAsRead(String id) => _setRead(id, read: true);

  /// Used by the swipe action and its Undo.
  Future<bool> markAsUnread(String id) => _setRead(id, read: false);

  Future<bool> _setRead(String id, {required bool read}) async {
    final current = state.value;
    if (current == null) return true;
    final notice = current.notices.where((n) => n.id == id).firstOrNull;
    // Double-tap guard: nothing to do, or a save for it is already running.
    if (notice == null ||
        notice.isRead == read ||
        current.pendingIds.contains(id)) {
      return true;
    }

    _apply({id}, read: read, pending: true);
    try {
      if (read) {
        await _repository.markAsRead(id);
      } else {
        await _repository.markAsUnread(id);
      }
      _apply({id}, read: read, pending: false);
      return true;
    } on Object {
      // Roll back only this notice; other changes made meanwhile stay.
      _apply({id}, read: !read, pending: false);
      return false;
    }
  }

  Future<bool> markAllAsRead() async {
    final current = state.value;
    if (current == null || current.markingAll) return true;
    final ids = {
      for (final n in current.notices)
        if (!n.isRead && !current.pendingIds.contains(n.id)) n.id,
    };
    if (ids.isEmpty) return true;

    _apply(ids, read: true, markingAll: true);
    try {
      await _repository.markAllAsRead(current.notices.map((n) => n.id));
      _apply(const {}, read: true, markingAll: false);
      return true;
    } on Object {
      _apply(ids, read: false, markingAll: false);
      return false;
    }
  }

  /// Sets the read flag of [ids] on the latest state (never a stale copy).
  void _apply(
    Set<String> ids, {
    required bool read,
    bool? pending,
    bool? markingAll,
  }) {
    final current = state.value;
    if (current == null || !ref.mounted) return;
    final pendingIds = switch (pending) {
      true => {...current.pendingIds, ...ids},
      false => current.pendingIds.difference(ids),
      null => current.pendingIds,
    };
    state = AsyncData(
      current.copyWith(
        notices: [
          for (final n in current.notices)
            ids.contains(n.id) ? n.copyWith(isRead: read) : n,
        ],
        pendingIds: pendingIds,
        markingAll: markingAll ?? current.markingAll,
      ),
    );
  }
}
