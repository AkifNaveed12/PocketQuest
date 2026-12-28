import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../core/widgets/common.dart';
import '../../l10n/app_localizations.dart';
import 'pip.dart';
import 'quest_rules.dart';

/// XP gained inside the current level, and what the level needs. Null at the top level.
({int done, int needed})? levelProgress(int xp) {
  final level = levelFor(xp);
  if (level == levelThresholds.length) return null;
  final floor = levelThresholds[level - 1];
  return (done: xp - floor, needed: levelThresholds[level] - floor);
}

Outfit? outfitNamed(String? name) =>
    name == null ? null : Outfit.values.asNameMap()[name];

class QuestScreen extends ConsumerWidget {
  const QuestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final xpState = ref.watch(xpProvider);
    final habits = ref.watch(habitsProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final milestones = ref.watch(milestonesProvider).value;
    final xp = xpState.value;

    Widget body;
    if (xpState.hasError) {
      body = LoadFailed(onRetry: () => ref.invalidate(xpProvider));
    } else if (xp == null || habits == null || settings == null) {
      body = const SizedBox.shrink();
    } else {
      final level = levelFor(xp);
      final progress = levelProgress(xp);
      final worn = outfitNamed(settings.equippedOutfit);
      const white = Colors.white;

      Widget habit(String title, String reward, bool done) => MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? colors.income : theme.colorScheme.outline,
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(done ? t.habitDone : reward),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      body = PageBody(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Radii.hero),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [colors.heroStart, colors.heroEnd],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                children: [
                  if (settings.companionVisible) ...[
                    HoppingPip(
                      pip: Pip(happy: habits.recordedToday, outfit: worn),
                    ),
                    const SizedBox(height: Space.lg),
                  ],
                  Text(
                    t.levelNumber(level),
                    style: theme.textTheme.headlineSmall!.copyWith(
                      color: white,
                    ),
                  ),
                  Text(t.totalXp(xp), style: const TextStyle(color: white)),
                  const SizedBox(height: Space.lg),
                  if (progress != null) ...[
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: progress.done / progress.needed,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        color: const Color(0xFF7FE0BC),
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                  ],
                  Text(
                    progress == null
                        ? t.topLevel
                        : t.xpToNext(
                            progress.needed - progress.done,
                            level + 1,
                          ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Space.xl),
          SectionTitle(t.habits),
          habit(
            t.habitRecord,
            t.xpReward(dailyRecordPoints),
            habits.recordedToday,
          ),
          habit(
            t.habitReview,
            t.xpReward(weeklyReviewPoints),
            habits.reviewedThisWeek,
          ),
          const SizedBox(height: Space.lg),
          if (settings.companionVisible) ...[
            SectionTitle(t.outfits),
            const SizedBox(height: Space.sm),
            _Outfits(level: level, worn: worn),
            const SizedBox(height: Space.lg),
          ],
          const Divider(),
          NavRow(
            icon: Icons.emoji_events_outlined,
            title: t.milestones,
            value: milestones == null
                ? null
                : t.milestonesEarned(
                    milestones.values.where((m) => m.earnedAt != null).length,
                    Milestone.values.length,
                  ),
            onTap: () => context.push('/quest/achievements'),
          ),
          const Divider(),
          const SizedBox(height: Space.lg),
          Text(
            t.xpNoCash,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(t.navQuest)),
      body: body,
    );
  }
}

String outfitName(AppLocalizations t, Outfit o) => switch (o) {
  Outfit.scarf => t.outfitScarf,
  Outfit.glasses => t.outfitGlasses,
  Outfit.cap => t.outfitCap,
  Outfit.cape => t.outfitCape,
};

class _Outfits extends ConsumerWidget {
  const _Outfits({required this.level, required this.worn});

  final int level;
  final Outfit? worn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Future<void> wear(Outfit? o) async {
      try {
        await ref.read(questRepositoryProvider).wear(o);
      } on Exception {
        if (context.mounted) showNotice(context, t.saveFailed);
      }
    }

    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        for (final o in [null, ...Outfit.values])
          () {
            final unlocked = o == null || level >= o.level;
            final selected = o == worn;
            return Semantics(
              button: unlocked,
              selected: selected,
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.card),
                onTap: unlocked ? () => wear(o) : null,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 96),
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: selected ? scheme.primaryContainer : scheme.surface,
                    borderRadius: BorderRadius.circular(Radii.card),
                    border: Border.all(
                      color: selected ? scheme.primary : scheme.outlineVariant,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Opacity(
                        opacity: unlocked ? 1 : 0.4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primaryContainer,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(Space.sm),
                            child: Pip(size: 48, outfit: o),
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(o == null ? t.outfitNone : outfitName(t, o)),
                      Text(
                        selected
                            ? t.wearing
                            : unlocked
                            ? t.wear
                            : t.unlocksAt(o.level),
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}

(IconData, String, String) milestoneText(
  AppLocalizations t,
  Milestone m,
) => switch (m) {
  Milestone.firstEntry => (Icons.edit_note, t.msFirstEntry, t.msFirstEntryHow),
  Milestone.recordingDays3 => (
    Icons.looks_3_outlined,
    t.msDays(3),
    t.msDaysHow(3),
  ),
  Milestone.recordingDays7 => (Icons.date_range, t.msDays(7), t.msDaysHow(7)),
  Milestone.recordingDays30 => (
    Icons.calendar_month,
    t.msDays(30),
    t.msDaysHow(30),
  ),
  Milestone.firstIncome => (
    Icons.add_circle_outline,
    t.msFirstIncome,
    t.msFirstIncomeHow,
  ),
  Milestone.firstExpense => (
    Icons.remove_circle_outline,
    t.msFirstExpense,
    t.msFirstExpenseHow,
  ),
  Milestone.customCategory => (
    Icons.category_outlined,
    t.msCategory,
    t.msCategoryHow,
  ),
  Milestone.firstReview => (Icons.insights, t.msReview, t.msReviewHow),
  Milestone.threeReviews => (
    Icons.fact_check_outlined,
    t.msReviews3,
    t.msReviews3How,
  ),
  Milestone.firstBudget => (Icons.pie_chart_outline, t.msBudget, t.msBudgetHow),
  Milestone.firstGoal => (Icons.flag_outlined, t.msGoal, t.msGoalHow),
  Milestone.goalLogs4 => (
    Icons.savings_outlined,
    t.msGoalLogs,
    t.msGoalLogsHow,
  ),
};

class MilestonesScreen extends ConsumerWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    final state = ref.watch(milestonesProvider);
    final all = state.value;
    return Scaffold(
      appBar: AppBar(title: Text(t.milestones)),
      body: state.hasError
          ? LoadFailed(onRetry: () => ref.invalidate(milestonesProvider))
          : all == null
          ? null
          : PageBody(
              children: [
                Text(
                  t.milestonesEarned(
                    all.values.where((m) => m.earnedAt != null).length,
                    all.length,
                  ),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: Space.sm),
                for (final MapEntry(key: m, value: progress) in all.entries)
                  () {
                    final (icon, title, how) = milestoneText(t, m);
                    final earned = progress.earnedAt;
                    return MergeSemantics(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: earned == null
                              ? theme.colorScheme.surfaceContainerHighest
                              : colors.incomeContainer,
                          foregroundColor: earned == null
                              ? theme.colorScheme.onSurfaceVariant
                              : colors.income,
                          child: Icon(icon, size: 20),
                        ),
                        title: Text(title),
                        subtitle: Text(
                          earned == null
                              ? m.target == 1
                                    ? how
                                    : '$how ${t.progressOf(progress.count, m.target)}'
                              : t.earnedOn(
                                  DateFormat('d MMM y', 'en').format(earned),
                                ),
                        ),
                        trailing: earned == null
                            ? null
                            : Icon(Icons.check_circle, color: colors.income),
                      ),
                    );
                  }(),
              ],
            ),
    );
  }
}
