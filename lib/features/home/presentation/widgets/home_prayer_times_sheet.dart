import 'package:material_ui/material_ui.dart';
import '../../../prayer_review/presentation/prayer_review_confirmation_bridge.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/services/prayer_times_service.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/prayer_time_formatter.dart';
import '../../../prayer_companion/application/prayer_companion_controller.dart';
import '../../../prayer_companion/domain/entities/prayer_companion.dart';
import '../../../prayer_companion/presentation/cubits/prayer_companion_cubit.dart';
import '../../../prayer_companion/presentation/widgets/prayer_companion_status.dart';
import '../theme/home_skin.dart';

import '../../../../core/utils/locale_number_formatter.dart';

/// Shows the full [HomePrayerTimesSheet] as a modal bottom sheet.
Future<void> showHomePrayerTimesSheet(
  BuildContext context, {
  required PrayerTimesSnapshot snapshot,
  required String hijriLabel,
  HomeSkin? skin,
  DateTime Function()? now,
  PrayerCompanionDaySummary? companionSummary,
  PrayerCompanionController? companionController,
  VoidCallback? onCompanionChanged,
}) {
  final themeSkin = skin ?? HomeSkin.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    builder: (context) => HomePrayerTimesSheet(
      snapshot: snapshot,
      hijriLabel: hijriLabel,
      skin: themeSkin,
      now: now,
      companionSummary: companionSummary,
      companionController: companionController,
      onCompanionChanged: onCompanionChanged,
    ),
  );
}

class HomePrayerTimesSheet extends StatefulWidget {
  const HomePrayerTimesSheet({
    super.key,
    required this.snapshot,
    required this.hijriLabel,
    this.skin,
    this.now,
    this.companionSummary,
    this.companionController,
    this.onCompanionChanged,
  });

  final PrayerTimesSnapshot snapshot;
  final String hijriLabel;
  final HomeSkin? skin;
  final DateTime Function()? now;

  /// Optional Prayer Companion projection. When null (feature off or
  /// unavailable) the sheet renders exactly like the legacy time list.
  final PrayerCompanionDaySummary? companionSummary;

  /// Optional Companion bridge used by the in-sheet action buttons.
  final PrayerCompanionController? companionController;

  /// Invoked once after a Companion action persists successfully (the host
  /// uses it to reload Home so statuses refresh).
  final VoidCallback? onCompanionChanged;

  @override
  State<HomePrayerTimesSheet> createState() => _HomePrayerTimesSheetState();
}

class _HomePrayerTimesSheetState extends State<HomePrayerTimesSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late PrayerCompanionDaySummary? _companionSummary;

  @override
  void initState() {
    super.initState();
    _companionSummary = widget.companionSummary;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void didUpdateWidget(covariant HomePrayerTimesSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.companionSummary != widget.companionSummary) {
      _companionSummary = widget.companionSummary;
    }
  }

  void _applySavedCompanionRecord(PrayerCompanionRecord record) {
    final summary = _companionSummary;
    if (summary == null) return;

    final previousStatus = summary.statusByPrayer[record.occurrence.prayerKey];
    final wasConfirmed = previousStatus == PrayerCompanionStatus.confirmed;
    final isConfirmed = record.status == PrayerCompanionStatus.confirmed;
    setState(() {
      _companionSummary = PrayerCompanionDaySummary(
        statusByPrayer: {
          ...summary.statusByPrayer,
          record.occurrence.prayerKey: record.status,
        },
        confirmedCount:
            summary.confirmedCount +
            (isConfirmed && !wasConfirmed ? 1 : 0) -
            (!isConfirmed && wasConfirmed ? 1 : 0),
        actionableOccurrence: isConfirmed ? null : summary.actionableOccurrence,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _weekdayName(BuildContext context, int weekday) {
    final l10n = context.l10n;
    return switch (weekday) {
      DateTime.monday => l10n.weekdayMonday,
      DateTime.tuesday => l10n.weekdayTuesday,
      DateTime.wednesday => l10n.weekdayWednesday,
      DateTime.thursday => l10n.weekdayThursday,
      DateTime.friday => l10n.weekdayFriday,
      DateTime.saturday => l10n.weekdaySaturday,
      DateTime.sunday => l10n.weekdaySunday,
      _ => '',
    };
  }

  /// Localized calculation-method label (mirrors the settings page).
  static String _prayerMethodLabel(BuildContext context, String method) {
    return switch (method) {
      'egyptian' => context.l10n.prayerMethodEgyptian,
      'umm_al_qura' => context.l10n.prayerMethodUmmAlQura,
      'karachi' => context.l10n.prayerMethodKarachi,
      'north_america' => context.l10n.prayerMethodNorthAmerica,
      _ => context.l10n.prayerMethodMwl,
    };
  }

  @override
  Widget build(BuildContext context) {
    final themeSkin = widget.skin ?? HomeSkin.of(context);
    final l10n = context.l10n;
    final currentTime = widget.now?.call() ?? DateTime.now();
    final weekday = _weekdayName(context, currentTime.weekday);
    final cityName = context.isArabic
        ? widget.snapshot.city.nameAr
        : widget.snapshot.city.nameEn;

    // V2 §34: city • calculation-method transparency. Shows the ACTIVE
    // method (user's manual choice), not just the city default.
    final prayerService = getIt.isRegistered<PrayerTimesService>()
        ? getIt<PrayerTimesService>()
        : null;
    final methodLabel = prayerService == null
        ? null
        : _prayerMethodLabel(context, prayerService.calculationMethod);

    final prayers = [
      _PrayerData(
        key: 'fajr',
        name: l10n.prayerFajr,
        time: widget.snapshot.fajr,
        icon: TaliaIcons.sunDim,
      ),
      _PrayerData(
        key: 'sunrise',
        name: l10n.prayerSunrise,
        time: widget.snapshot.sunrise,
        icon: TaliaIcons.sunrise,
      ),
      _PrayerData(
        key: 'dhuhr',
        name: l10n.prayerDhuhr,
        time: widget.snapshot.dhuhr,
        icon: TaliaIcons.sun,
      ),
      _PrayerData(
        key: 'asr',
        name: l10n.prayerAsr,
        time: widget.snapshot.asr,
        icon: TaliaIcons.cloudSun,
      ),
      _PrayerData(
        key: 'maghrib',
        name: l10n.prayerMaghrib,
        time: widget.snapshot.maghrib,
        icon: TaliaIcons.sunset,
      ),
      _PrayerData(
        key: 'isha',
        name: l10n.prayerIsha,
        time: widget.snapshot.isha,
        icon: TaliaIcons.moonStar,
      ),
    ];

    final summary = _companionSummary;
    final companionActive =
        summary != null && widget.companionController != null;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: themeSkin.scaffold,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
        border: Border(
          top: BorderSide(color: themeSkin.glassBorder, width: 1.5),
        ),
        boxShadow: themeSkin.shadow,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: themeSkin.glassBorder,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                ),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: themeSkin.gold.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: themeSkin.gold.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Icon(
                      TaliaIcons.prayer,
                      color: themeSkin.gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.homePrayerTimesSheetTitle,
                          style: AppTypography.titleMedium.copyWith(
                            color: themeSkin.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              weekday,
                              style: AppTypography.bodySmall.copyWith(
                                color: themeSkin.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (widget.hijriLabel.isNotEmpty) ...[
                              Text(
                                '•',
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                ),
                              ),
                              Text(
                                widget.hijriLabel,
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                ),
                              ),
                            ],
                            Text(
                              '•',
                              style: AppTypography.bodySmall.copyWith(
                                color: themeSkin.textSecondary,
                              ),
                            ),
                            Text(
                              cityName,
                              style: AppTypography.bodySmall.copyWith(
                                color: themeSkin.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (methodLabel != null) ...[
                              Text(
                                '•',
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                ),
                              ),
                              Text(
                                methodLabel,
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                ),
                              ),
                            ],
                            if (summary != null) ...[
                              Text(
                                '•',
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                ),
                              ),
                              Text(
                                l10n.prayerCompanionConfirmedCount(
                                  LocaleNumberFormatter.format(
                                    (summary.confirmedCount).toString(),
                                    l10n.localeName,
                                  ),
                                  LocaleNumberFormatter.format(
                                    (PrayerCompanionDaySummary
                                            .totalObligatoryPrayers)
                                        .toString(),
                                    l10n.localeName,
                                  ),
                                ),
                                style: AppTypography.bodySmall.copyWith(
                                  color: themeSkin.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      TaliaIcons.close,
                      color: themeSkin.textSecondary,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: AppSpacing.md),
            // Prayer rows list
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.xs,
                  AppSpacing.pagePadding,
                  AppSpacing.lg,
                ),
                itemCount: prayers.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final prayer = prayers[index];
                  final isNext = prayer.key == widget.snapshot.nextName;
                  final isPast =
                      prayer.time != null &&
                      currentTime.isAfter(prayer.time!) &&
                      !isNext;

                  final start = (index * 0.08).clamp(0.0, 1.0);
                  final end = (start + 0.45).clamp(0.0, 1.0);
                  final animation = CurvedAnimation(
                    parent: _controller,
                    curve: Interval(start, end, curve: Curves.easeOutCubic),
                  );

                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      if (MediaQuery.disableAnimationsOf(context)) {
                        return child!;
                      }
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.2),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _PrayerCard(
                      prayer: prayer,
                      isNext: isNext,
                      isPast: isPast,
                      minutesUntil: widget.snapshot.minutesUntil,
                      skin: themeSkin,
                      companionStatus: summary == null
                          ? null
                          : _companionStatusFor(summary, prayer.key),
                      companionAction:
                          companionActive &&
                              summary.actionableOccurrence != null &&
                              _prayerKeyForRow(prayer.key) ==
                                  summary.actionableOccurrence!.prayerKey
                          ? _CompanionActionData(
                              occurrence: summary.actionableOccurrence!,
                              controller: widget.companionController!,
                              onSaved: _applySavedCompanionRecord,
                              onChanged: widget.onCompanionChanged,
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrayerData {
  const _PrayerData({
    required this.key,
    required this.name,
    required this.time,
    required this.icon,
  });

  final String key;
  final String name;
  final DateTime? time;
  final IconData icon;
}

class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.prayer,
    required this.isNext,
    required this.isPast,
    required this.minutesUntil,
    required this.skin,
    this.companionStatus,
    this.companionAction,
  });

  final _PrayerData prayer;
  final bool isNext;
  final bool isPast;
  final int minutesUntil;
  final HomeSkin skin;
  final PrayerCompanionStatus? companionStatus;
  final _CompanionActionData? companionAction;

  String _formatTime(BuildContext context, DateTime? time) {
    if (time == null) return '--:--';
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = context.isArabic
        ? (time.hour >= 12 ? 'م' : 'ص')
        : (time.hour >= 12 ? 'PM' : 'AM');
    return context.digitText('$hour12:$minute $period');
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = _formatTime(context, prayer.time);
    final isArabic = context.isArabic;

    Color backgroundColor;
    Border? border;
    List<BoxShadow>? shadows;
    double opacity = 1.0;

    if (isNext) {
      backgroundColor = skin.gold.withValues(alpha: 0.12);
      border = Border.all(color: skin.gold, width: 1.5);
      shadows = [
        BoxShadow(
          color: skin.gold.withValues(alpha: 0.18),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];
    } else if (isPast) {
      backgroundColor = skin.glassFill.withValues(alpha: 0.5);
      border = Border.all(color: skin.glassBorder.withValues(alpha: 0.5));
      opacity = 0.65;
    } else {
      backgroundColor = skin.glassFill;
      border = Border.all(color: skin.glassBorder);
    }

    return Opacity(
      opacity: opacity,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: border,
          boxShadow: shadows,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isNext
                        ? skin.gold.withValues(alpha: 0.2)
                        : skin.scaffold.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    prayer.icon,
                    color: isNext ? skin.gold : skin.textSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        prayer.name,
                        style: AppTypography.bodyLarge.copyWith(
                          color: isNext ? skin.gold : skin.textPrimary,
                          fontWeight: isNext
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                      if (isNext) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: skin.gold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusFull,
                            ),
                            border: Border.all(
                              color: skin.gold.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                TaliaIcons.clock,
                                size: 11,
                                color: skin.gold,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                formatPrayerRemainingTimeCompact(
                                  minutesUntil,
                                  isArabic: isArabic,
                                ),
                                style: AppTypography.labelSmall.copyWith(
                                  color: skin.gold,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      formattedTime,
                      style: AppTypography.titleSmall.copyWith(
                        color: isNext ? skin.gold : skin.textPrimary,
                        fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    if (isPast) ...[
                      // V2 §33: elapsed time alone never implies completion —
                      // the dimmed card IS the neutral past state. A
                      // completion status appears only when the Prayer
                      // Companion confirms (companionStatus below).
                      const SizedBox(width: AppSpacing.xs),
                      Icon(
                        TaliaIcons.history,
                        size: 16,
                        color: skin.textSecondary.withValues(alpha: 0.7),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (companionStatus != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  // Aligns the status chip under the prayer name column.
                  const SizedBox(width: 36 + AppSpacing.md),
                  PrayerCompanionStatusWidget(
                    status: companionStatus!,
                    isPast: isPast,
                    prayerName: prayer.name,
                    skin: skin,
                  ),
                ],
              ),
            ],
            if (companionAction != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _CompanionActionRow(data: companionAction!, skin: skin),
            ],
          ],
        ),
      ),
    );
  }
}

/// Maps a sheet row key to its [PrayerKey]; sunrise and unknown rows return
/// null so they never receive Companion state.
PrayerKey? _prayerKeyForRow(String key) {
  for (final prayerKey in PrayerKey.values) {
    if (prayerKey.name == key) return prayerKey;
  }
  return null;
}

/// Resolves the Companion status for one row, or null for non-obligatory
/// rows (sunrise) that carry no Companion state.
PrayerCompanionStatus? _companionStatusFor(
  PrayerCompanionDaySummary summary,
  String key,
) {
  final prayerKey = _prayerKeyForRow(key);
  if (prayerKey == null) return null;
  return summary.statusByPrayer[prayerKey] ?? PrayerCompanionStatus.unconfirmed;
}

class _CompanionActionData {
  const _CompanionActionData({
    required this.occurrence,
    required this.controller,
    this.onSaved,
    this.onChanged,
  });

  final PrayerOccurrence occurrence;
  final PrayerCompanionController controller;
  final ValueChanged<PrayerCompanionRecord>? onSaved;
  final VoidCallback? onChanged;
}

/// The in-sheet Companion action group for the current actionable prayer.
///
/// Buttons are disabled while a submission is in flight. A successful save
/// updates the open sheet and asks the host to reload Home; a failure surfaces
/// a recoverable snackbar without ever showing a false success.
class _CompanionActionRow extends StatelessWidget {
  const _CompanionActionRow({required this.data, required this.skin});

  final _CompanionActionData data;
  final HomeSkin skin;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => PrayerCompanionCubit(
        controller: data.controller,
        occurrence: data.occurrence,
      ),
      child: BlocConsumer<PrayerCompanionCubit, PrayerCompanionState>(
        listener: (context, state) {
          if (state is PrayerCompanionSuccess) {
            data.onSaved?.call(state.record);
            data.onChanged?.call();
          } else if (state is PrayerCompanionFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.errorOccurred)));
          }
        },
        builder: (context, state) {
          final submitting = state is PrayerCompanionSubmitting;
          final cubit = context.read<PrayerCompanionCubit>();
          return Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _actionButton(
                context,
                label: l10n.prayerCompanionActionConfirm,
                command: PrayerCompanionCommand.confirm,
                enabled: !submitting,
                cubit: cubit,
              ),
              _actionButton(
                context,
                label: l10n.prayerCompanionActionPrayNow,
                command: PrayerCompanionCommand.prayNow,
                enabled: !submitting,
                cubit: cubit,
              ),
              _actionButton(
                context,
                label: l10n.prayerCompanionActionRemindLater,
                command: PrayerCompanionCommand.remindLater,
                enabled: !submitting,
                cubit: cubit,
              ),
              _actionButton(
                context,
                label: l10n.prayerCompanionActionNotYet,
                command: PrayerCompanionCommand.notYet,
                enabled: !submitting,
                cubit: cubit,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required PrayerCompanionCommand command,
    required bool enabled,
    required PrayerCompanionCubit cubit,
  }) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: OutlinedButton(
        onPressed: enabled ? () => submitPrayerCompanionWithReview(
          context, cubit, data.occurrence, command) : null,
        style: OutlinedButton.styleFrom(
          foregroundColor: skin.gold,
          side: BorderSide(color: skin.gold.withValues(alpha: 0.5)),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          minimumSize: const Size(0, 34),
          textStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
