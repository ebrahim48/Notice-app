import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import '../utils/notice_l10n.dart';
import '../utils/relative_time.dart';

/// One notice. Tapping opens it in place: the card grows to show the full
/// text. There is no detail screen.
///
/// Unread does not rely on colour: an unread card has a bold title and a
/// "New" text label; a read card has a regular title and fades back.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.serverTime,
    required this.expanded,
    required this.onTap,
    required this.onSwipe,
    required this.onOpenLink,
  });

  final Notice notice;
  final DateTime serverTime;
  final bool expanded;
  final VoidCallback onTap;

  /// Swipe either way toggles read / unread.
  final VoidCallback onSwipe;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final palette = context.palette;
    final theme = Theme.of(context);
    final unread = !notice.isRead;
    final title = notice.title(context);
    final meta =
        '${RelativeTime.between(notice.publishedAt, serverTime).label(context)}'
        ' · ${notice.category.label(context)}';

    final content = Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _CategoryTile(category: notice.category),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: unread
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: spacing.xxs),
                        Text(
                          meta,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (unread) ...[
                    SizedBox(width: spacing.sm),
                    Text(
                      context.tr('notice.new'),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: expanded
                    ? _ExpandedBody(notice: notice, onOpenLink: onOpenLink)
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      confirmDismiss: (_) async {
        onSwipe();
        return false; // Never remove the card; swiping only toggles.
      },
      background: _SwipeBackground(
        unread: unread,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _SwipeBackground(
        unread: unread,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: Semantics(
        button: true,
        expanded: expanded,
        value: context.tr(unread ? 'notice.unread' : 'notice.read'),
        hint: context.tr(expanded ? 'notice.tapToClose' : 'notice.tapToOpen'),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          // Read notices fade back, unless open for reading.
          opacity: unread || expanded ? 1 : 0.55,
          child: content,
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category});

  final NoticeCategory category;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final palette = context.palette;
    return ExcludeSemantics(
      child: Container(
        width: spacing.iconTile,
        height: spacing.iconTile,
        decoration: BoxDecoration(
          color: palette.iconTile,
          borderRadius: BorderRadius.circular(spacing.radiusSm),
        ),
        child: Icon(category.icon, color: palette.iconTileForeground),
      ),
    );
  }
}

class _ExpandedBody extends StatelessWidget {
  const _ExpandedBody({required this.notice, required this.onOpenLink});

  final Notice notice;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final theme = Theme.of(context);
    final link = notice.link;

    return Padding(
      padding: EdgeInsets.only(top: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: context.palette.cardBorder),
          SizedBox(height: spacing.md),
          Text(
            notice.body(context),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
          if (link != null) ...[
            SizedBox(height: spacing.md),
            ActionChip(
              avatar: Icon(
                Icons.attach_file,
                size: spacing.lg,
                color: theme.colorScheme.primary,
              ),
              label: Text(context.tr('notice.attachment')),
              tooltip: link,
              onPressed: () => onOpenLink(link),
            ),
          ],
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.unread, required this.alignment});

  final bool unread;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unread
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            color: scheme.onPrimaryContainer,
          ),
          SizedBox(width: spacing.sm),
          Text(
            context.tr(unread ? 'swipe.markRead' : 'swipe.markUnread'),
            style: TextStyle(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
