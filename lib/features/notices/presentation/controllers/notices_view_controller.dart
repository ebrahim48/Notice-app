import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notices_view_controller.g.dart';

/// The chips above the list. All and Unread are required; the category
/// chips are the brief's bonus.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => !notice.isRead,
    NoticeFilter.exams => notice.category == NoticeCategory.exams,
    NoticeFilter.classes => notice.category == NoticeCategory.classes,
    NoticeFilter.general => notice.category == NoticeCategory.general,
  };
}

@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// Which notice is open in place. Only one at a time; null when none.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() {
    // Changing the filter closes the open notice.
    ref.watch(selectedFilterProvider);
    return null;
  }

  void toggle(String id) => state = state == id ? null : id;

  void collapse(String id) {
    if (state == id) state = null;
  }
}

/// The notices the list shows for [filter].
///
/// Under Unread, the open notice stays visible after it is marked read,
/// so it does not vanish from under the user's finger.
List<Notice> visibleNotices(
  List<Notice> notices,
  NoticeFilter filter, {
  String? expandedId,
}) => [
  for (final n in notices)
    if (filter.matches(n) || n.id == expandedId) n,
];
