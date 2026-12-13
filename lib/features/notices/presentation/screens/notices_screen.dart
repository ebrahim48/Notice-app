import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import '../../../../core/widgets/status_view.dart';
import '../../domain/entities/notice.dart';
import '../../domain/failures/notices_failure.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_view_controller.dart';
import '../widgets/debug_sheet.dart';
import '../widgets/filter_bar.dart';
import '../widgets/notice_card.dart';
import '../widgets/notices_skeleton.dart';

/// The only screen: notices, filters and every state (loading, empty,
/// error, all caught up).
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(noticesControllerProvider);
    final data = async.listData;
    final hasNotices = data != null && data.notices.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('notices.title')),
        actions: [
          if (hasNotices)
            TextButton(
              key: const Key('mark-all-read'),
              onPressed: data.unreadCount > 0 && !data.markingAll
                  ? () => _markAllRead(context, ref)
                  : null,
              child: Text(context.tr('notices.markAllRead')),
            ),
          const _MoreMenu(),
        ],
      ),
      body: Column(
        children: [
          if (hasNotices)
            FilterBar(
              selected: ref.watch(selectedFilterProvider),
              unreadCount: data.unreadCount,
              onSelected: ref.read(selectedFilterProvider.notifier).select,
            ),
          Expanded(child: _Body(async: async)),
        ],
      ),
    );
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAllAsRead();
    if (ok || !context.mounted) return;
    showNoticeSnack(
      context,
      context.tr('snack.markAllFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () => _markAllRead(context, ref),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.async});

  final AsyncValue<NoticesState> async;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final scheme = Theme.of(context).colorScheme;
    final controller = ref.read(noticesControllerProvider.notifier);
    final data = async.listData;

    // Loading (first load or Retry): skeletons only, no pull to refresh.
    if (async.isLoading) return const NoticesSkeleton();

    final Widget child;
    if (data == null) {
      final network = async.error is NetworkFailure;
      child = StatusView(
        icon: Icons.warning_amber_rounded,
        iconColor: palette.mutedText,
        iconBackground: palette.errorTint,
        title: context.tr('states.errorTitle'),
        message: context.tr(
          network ? 'states.errorNetwork' : 'states.errorServer',
        ),
        action: FilledButton(
          key: const Key('retry'),
          onPressed: controller.retry,
          child: Text(context.tr('actions.retry')),
        ),
      );
    } else if (data.notices.isEmpty) {
      child = StatusView(
        icon: Icons.campaign_outlined,
        iconColor: scheme.primary,
        iconBackground: palette.emptyTint,
        title: context.tr('states.emptyTitle'),
        message: context.tr('states.emptyMessage'),
      );
    } else {
      child = _NoticeList(state: data);
    }

    return RefreshIndicator(
      onRefresh: () async {
        final ok = await controller.refresh();
        if (!ok && data != null && context.mounted) {
          showNoticeSnack(context, context.tr('snack.refreshFailed'));
        }
      },
      child: child,
    );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList({required this.state});

  final NoticesState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final palette = context.palette;
    final scheme = Theme.of(context).colorScheme;
    final filter = ref.watch(selectedFilterProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final notices = visibleNotices(
      state.notices,
      filter,
      expandedId: expandedId,
    );

    if (notices.isEmpty) {
      final caughtUp = filter == NoticeFilter.unread;
      return StatusView(
        icon: caughtUp ? Icons.task_alt_rounded : Icons.inbox_outlined,
        iconColor: scheme.primary,
        iconBackground: palette.emptyTint,
        title: context.tr(
          caughtUp ? 'states.caughtUpTitle' : 'states.categoryEmptyTitle',
        ),
        message: context.tr(
          caughtUp ? 'states.caughtUpMessage' : 'states.categoryEmptyMessage',
        ),
      );
    }

    return Semantics(
      label: context.tr('notices.listLabel'),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          spacing.lg,
          spacing.sm,
          spacing.lg,
          spacing.xxl,
        ),
        itemCount: notices.length,
        separatorBuilder: (_, _) => SizedBox(height: spacing.md),
        itemBuilder: (context, index) {
          final notice = notices[index];
          return NoticeCard(
            key: ValueKey(notice.id),
            notice: notice,
            serverTime: state.serverTime,
            expanded: notice.id == expandedId,
            onTap: () => _open(context, ref, notice),
            onSwipe: () => _toggleRead(context, ref, notice),
            onOpenLink: (link) => _openLink(context, link),
          );
        },
      ),
    );
  }

  /// Opens (or closes) the notice in place and marks it read straight away.
  Future<void> _open(BuildContext context, WidgetRef ref, Notice notice) async {
    ref.read(expandedNoticeProvider.notifier).toggle(notice.id);
    if (notice.isRead) return;
    await _markRead(context, ref, notice.id);
  }

  Future<void> _markRead(BuildContext context, WidgetRef ref, String id) async {
    final ok = await ref
        .read(noticesControllerProvider.notifier)
        .markAsRead(id);
    if (ok || !context.mounted) return;
    // Rolled back: the notice is unread again. Close it so the "New"
    // label is visible, and offer Retry. Never a raw error.
    ref.read(expandedNoticeProvider.notifier).collapse(id);
    showNoticeSnack(
      context,
      context.tr('snack.markReadFailed'),
      actionLabel: context.tr('actions.retry'),
      onAction: () => _markRead(context, ref, id),
    );
  }

  /// Swipe: flip read / unread, with Undo.
  Future<void> _toggleRead(
    BuildContext context,
    WidgetRef ref,
    Notice notice, {
    bool offerUndo = true,
  }) async {
    final controller = ref.read(noticesControllerProvider.notifier);
    final toRead = !notice.isRead;
    final ok = toRead
        ? await controller.markAsRead(notice.id)
        : await controller.markAsUnread(notice.id);
    if (!context.mounted) return;

    final flipped = notice.copyWith(isRead: toRead);
    if (ok) {
      if (!offerUndo) return;
      showNoticeSnack(
        context,
        context.tr(toRead ? 'snack.markedRead' : 'snack.markedUnread'),
        actionLabel: context.tr('actions.undo'),
        onAction: () => _toggleRead(context, ref, flipped, offerUndo: false),
      );
    } else {
      showNoticeSnack(
        context,
        context.tr(toRead ? 'snack.markReadFailed' : 'snack.markUnreadFailed'),
        actionLabel: context.tr('actions.retry'),
        onAction: () => _toggleRead(context, ref, notice, offerUndo: offerUndo),
      );
    }
  }

  Future<void> _openLink(BuildContext context, String link) async {
    final uri = Uri.tryParse(link);
    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } on Object {
        opened = false;
      }
    }
    if (!opened && context.mounted) {
      showNoticeSnack(context, context.tr('snack.linkFailed'));
    }
  }
}

class _MoreMenu extends ConsumerWidget {
  const _MoreMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final isBangla = context.locale.languageCode == 'bn';

    return PopupMenuButton<_MenuAction>(
      key: const Key('more-menu'),
      tooltip: context.tr('menu.more'),
      onSelected: (action) => switch (action) {
        _MenuAction.language => context.setLocale(
          Locale(isBangla ? 'en' : 'bn'),
        ),
        _MenuAction.theme =>
          ref.read(themeModeControllerProvider.notifier).toggle(brightness),
        _MenuAction.debug => DebugSheet.show(context),
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _MenuAction.language,
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text(context.tr('menu.language')),
          ),
        ),
        PopupMenuItem(
          value: _MenuAction.theme,
          child: ListTile(
            leading: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            title: Text(
              context.tr(
                brightness == Brightness.dark
                    ? 'menu.lightMode'
                    : 'menu.darkMode',
              ),
            ),
          ),
        ),
        PopupMenuItem(
          value: _MenuAction.debug,
          child: ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(context.tr('menu.debug')),
          ),
        ),
      ],
    );
  }
}

enum _MenuAction { language, theme, debug }

/// Shows one snackbar at a time, replacing any that is on screen.
void showNoticeSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      // Auto-hide even with an action; the list itself is never blocked.
      persist: false,
      duration: const Duration(seconds: 4),
      action: actionLabel == null || onAction == null
          ? null
          : SnackBarAction(
              label: actionLabel.toUpperCase(),
              onPressed: onAction,
            ),
    ),
  );
}

extension on AsyncValue<NoticesState> {
  /// The list to show, or null while loading (first load or Retry) or
  /// after a failed load.
  ///
  /// Riverpod 3 keeps the previous value through loading and error, so
  /// `value` alone is not enough. Pull to refresh never puts the state
  /// into loading or error, so the list stays on screen while it runs.
  NoticesState? get listData => isLoading || hasError ? null : value;
}
