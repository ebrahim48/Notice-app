import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// How long ago something was published, before it is put into words.
/// Kept free of localisation so the rules are easy to unit test.
sealed class RelativeTime {
  const RelativeTime();

  /// Compares [published] with [now] (the server's clock) in local time.
  factory RelativeTime.between(DateTime published, DateTime now) {
    final p = published.toLocal();
    final n = now.toLocal();
    final diff = n.difference(p);
    final days = DateUtils.dateOnly(n).difference(DateUtils.dateOnly(p)).inDays;

    if (diff.inMinutes < 1) return const JustNow();
    if (diff.inMinutes < 60) return MinutesAgo(diff.inMinutes);
    if (days <= 0) return HoursAgo(diff.inHours);
    if (days == 1) return const Yesterday();
    if (days < 7) return Weekday(p);
    return OnDate(p);
  }
}

final class JustNow extends RelativeTime {
  const JustNow();
}

final class MinutesAgo extends RelativeTime {
  const MinutesAgo(this.minutes);
  final int minutes;
}

final class HoursAgo extends RelativeTime {
  const HoursAgo(this.hours);
  final int hours;
}

final class Yesterday extends RelativeTime {
  const Yesterday();
}

final class Weekday extends RelativeTime {
  const Weekday(this.date);
  final DateTime date;
}

final class OnDate extends RelativeTime {
  const OnDate(this.date);
  final DateTime date;
}

extension RelativeTimeLabel on RelativeTime {
  /// "2 h ago", "Yesterday", "Mon", "1 Dec" — or the Bangla equivalent,
  /// with Bangla digits.
  String label(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    String number(int value) =>
        NumberFormat.decimalPattern(locale).format(value);

    return switch (this) {
      JustNow() => context.tr('time.justNow'),
      MinutesAgo(:final minutes) => context.tr(
        'time.minutesAgo',
        args: [number(minutes)],
      ),
      HoursAgo(:final hours) => context.tr(
        'time.hoursAgo',
        args: [number(hours)],
      ),
      Yesterday() => context.tr('time.yesterday'),
      Weekday(:final date) => DateFormat.E(locale).format(date),
      OnDate(:final date) => DateFormat.MMMd(locale).format(date),
    };
  }
}
