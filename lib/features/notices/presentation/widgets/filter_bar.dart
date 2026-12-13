import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../controllers/notices_view_controller.dart';

/// All / Unread / category chips. The Unread chip carries the unread
/// count badge, which counts down the moment a notice is opened.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selected;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Padding(
      padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.sm),
      // Full width, start-aligned: every row of chips lines up with the
      // left edge of the cards below (a Column would centre the Wrap).
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.start,
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final filter in NoticeFilter.values)
              ChoiceChip(
                label: filter == NoticeFilter.unread
                    ? _UnreadLabel(
                        count: unreadCount,
                        selected: selected == filter,
                      )
                    : Text(context.tr('filters.${filter.name}')),
                selected: selected == filter,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => onSelected(filter),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnreadLabel extends StatelessWidget {
  const _UnreadLabel({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    final locale = context.locale.toLanguageTag();
    final countText = NumberFormat.decimalPattern(locale).format(count);

    return Semantics(
      label:
          '${context.tr('filters.unread')}, '
          '${context.tr('notices.unreadCount', args: [countText])}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.tr('filters.unread')),
          if (count > 0) ...[
            SizedBox(width: spacing.xs + spacing.xxs),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Container(
                key: ValueKey(count),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.xs + spacing.xxs,
                  vertical: spacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: selected ? scheme.onPrimary : scheme.primary,
                  borderRadius: BorderRadius.circular(spacing.radiusSm),
                ),
                child: Text(
                  countText,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.primary : scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
