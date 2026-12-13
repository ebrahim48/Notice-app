import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/theme/app_spacing.dart';

/// Bottom sheet with the brief's "small debug switch": make the next load
/// or save fail once (or the next load come back empty).
class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const DebugSheet(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final switches = ref.watch(debugSwitchesProvider);
    final notifier = ref.read(debugSwitchesProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing.lg),
              child: Text(
                context.tr('debug.title'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                spacing.lg,
                spacing.xs,
                spacing.lg,
                spacing.sm,
              ),
              child: Text(
                context.tr('debug.note'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            SwitchListTile(
              key: const Key('debug-fail-load'),
              title: Text(context.tr('debug.failNextLoad')),
              subtitle: Text(context.tr('debug.failNextLoadHint')),
              value: switches.failNextLoad,
              onChanged: notifier.setFailNextLoad,
            ),
            SwitchListTile(
              key: const Key('debug-fail-save'),
              title: Text(context.tr('debug.failNextSave')),
              subtitle: Text(context.tr('debug.failNextSaveHint')),
              value: switches.failNextSave,
              onChanged: notifier.setFailNextSave,
            ),
            SwitchListTile(
              key: const Key('debug-empty-load'),
              title: Text(context.tr('debug.emptyNextLoad')),
              subtitle: Text(context.tr('debug.emptyNextLoadHint')),
              value: switches.emptyNextLoad,
              onChanged: notifier.setEmptyNextLoad,
            ),
          ],
        ),
      ),
    );
  }
}
