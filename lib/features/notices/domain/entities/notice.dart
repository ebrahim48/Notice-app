import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { exams, classes, general }

/// A single notice, in both languages the app supports.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,

    /// An optional link, shown as an attachment chip.
    String? link,
  }) = _Notice;
}

/// What one load returns: the notices plus the server clock, so relative
/// times ("2 h ago") do not depend on a wrong device clock.
@freezed
abstract class NoticesFeed with _$NoticesFeed {
  const factory NoticesFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesFeed;
}
