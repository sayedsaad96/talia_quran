import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/memorization/similar_ayah/ayah_comparison_aligner.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_widgets.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../domain/entities/confusion_pair.dart';
import '../../domain/entities/similar_ayah_reference_pair.dart';
import '../cubits/similar_ayah_trainer_cubit.dart';
import '../widgets/similar_ayah_label.dart';
import '../widgets/similar_ayah_pair_card.dart';
import '../widgets/similar_ayah_passage_card.dart';
import '../widgets/similar_ayah_surah_group.dart';
import '../widgets/similar_ayah_trainer_fragments.dart';

/// Presentation-only historical practice; construction is supplied by routing.
final class SimilarAyahTrainerPage extends StatelessWidget {
  const SimilarAyahTrainerPage({super.key, required this.cubit});

  final SimilarAyahTrainerCubit cubit;

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: cubit, child: const _TrainerView());
}

final class _TrainerView extends StatelessWidget {
  const _TrainerView();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SimilarAyahTrainerCubit, SimilarAyahTrainerState>(
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(context.l10n.similarAyahTrainerTitle),
            leading: state.selected == null
                ? null
                : BackButton(
                    onPressed: context
                        .read<SimilarAyahTrainerCubit>()
                        .showPairs,
                  ),
          ),
          body: SafeArea(child: _body(context, state)),
        ),
      );

  Widget _body(BuildContext context, SimilarAyahTrainerState state) {
    if (!state.available || state.gated) {
      return SimilarAyahTrainerNotice(
        message: context.l10n.similarAyahTrainerUnavailable,
        icon: TaliaIcons.lock,
      );
    }
    if (state.indexUnavailable) {
      return SimilarAyahTrainerNotice(
        message: context.l10n.similarAyahIndexUnavailable,
        icon: TaliaIcons.library,
      );
    }
    if (state.loading && state.selected == null) {
      return const LoadingWidget();
    }
    if (state.failed) return _Retry(pair: state.selected);
    if (state.selected != null) return _Practice(state: state);
    if (state.related.isNotEmpty) return _RelatedList(pairs: state.related);
    if (state.pairs.isEmpty && state.browsing.isEmpty) {
      return SimilarAyahTrainerNotice(
        message: context.l10n.similarAyahTrainerEmpty,
        icon: TaliaIcons.swapHorizontal,
      );
    }
    return _PairList(pairs: state.pairs, browsing: state.browsing);
  }
}

final class _PairList extends StatelessWidget {
  const _PairList({required this.pairs, required this.browsing});
  final List<ConfusionPair> pairs;
  final List<SimilarAyahReferencePair> browsing;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.pagePadding,
      AppSpacing.lg,
      AppSpacing.pagePadding,
      AppSpacing.xxl,
    ),
    children: [
      const SimilarAyahTrainerInfoBanner(),
      if (pairs.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.lg),
        SectionHeader(
          title: context.l10n.similarAyahHistoryTitle,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final pair in pairs)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SimilarAyahPairCard(
              targetSurahId: pair.targetSurahId,
              targetAyahNumber: pair.targetAyahNumber,
              otherSurahId: pair.otherSurahId,
              otherAyahNumber: pair.otherAyahNumber,
              count: pair.count,
              onTap: () =>
                  context.read<SimilarAyahTrainerCubit>().choose(pair),
            ),
          ),
      ],
      if (browsing.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sectionGap),
        SectionHeader(
          title: context.l10n.similarAyahBrowseTitle,
          padding: EdgeInsets.zero,
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final group in groupBrowsingBySurah(browsing))
          SimilarAyahSurahGroup(
            group: group,
            onPairTap: (pair) =>
                context.read<SimilarAyahTrainerCubit>().chooseReference(pair),
          ),
      ],
    ],
  );
}

/// Related positions for one ayah opened from the ayah options sheet: a
/// summary of the requested ayah, then each similar position as a card.
final class _RelatedList extends StatelessWidget {
  const _RelatedList({required this.pairs});
  final List<SimilarAyahReferencePair> pairs;

  @override
  Widget build(BuildContext context) {
    final head = pairs.first;
    final accent = context.tokens.accent;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.lg,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      children: [
        const SimilarAyahTrainerInfoBanner(),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(TaliaIcons.target, size: 20, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.similarAyahRelatedTitle,
                      style: AppTypography.bodySmall.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      similarAyahLabel(
                        context,
                        head.targetSurahId,
                        head.targetAyahNumber,
                      ),
                      style: AppTypography.titleMedium.copyWith(
                        color: context.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final pair in pairs)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: SimilarAyahPairCard(
              targetSurahId: pair.targetSurahId,
              targetAyahNumber: pair.targetAyahNumber,
              otherSurahId: pair.otherSurahId,
              otherAyahNumber: pair.otherAyahNumber,
              onTap: () =>
                  context.read<SimilarAyahTrainerCubit>().chooseReference(pair),
            ),
          ),
      ],
    );
  }
}

final class _Practice extends StatelessWidget {
  const _Practice({required this.state});
  final SimilarAyahTrainerState state;

  @override
  Widget build(BuildContext context) {
    final target = state.target;
    final other = state.other;
    if (state.loading || target == null || other == null) {
      return const LoadingWidget();
    }
    final comparison = const AyahComparisonAligner().align(
      leftText: target.ayah.text,
      rightText: other.ayah.text,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.lg,
        AppSpacing.pagePadding,
        AppSpacing.xxl,
      ),
      children: [
        _PairSummaryHeader(target: target.ayah, other: other.ayah),
        const SizedBox(height: AppSpacing.md),
        if (state.practiceMode && !state.revealTarget)
          ..._practiceChildren(context, target)
        else
          ..._comparisonChildren(context, target, other, comparison),
      ],
    );
  }

  List<Widget> _practiceChildren(
    BuildContext context,
    SimilarAyahTrainerPassage target,
  ) => [
    if (target.previous != null)
      SimilarAyahPassageCard(
        role: SimilarAyahPassageRole.previous,
        label: context.l10n.similarAyahTrainerPrevious,
        passage: target.previous!,
      )
    else
      Text(context.l10n.similarAyahTrainerNoPrevious),
    const SizedBox(height: AppSpacing.md),
    SimilarAyahHiddenTargetCard(
      onReveal: context.read<SimilarAyahTrainerCubit>().revealTarget,
    ),
  ];

  List<Widget> _comparisonChildren(
    BuildContext context,
    SimilarAyahTrainerPassage target,
    SimilarAyahTrainerPassage other,
    AyahComparisonAlignment comparison,
  ) => [
    if (target.previous != null)
      SimilarAyahPassageCard(
        role: SimilarAyahPassageRole.previous,
        label: context.l10n.similarAyahTrainerPrevious,
        passage: target.previous!,
      )
    else
      Text(context.l10n.similarAyahTrainerNoPrevious),
    const SizedBox(height: AppSpacing.md),
    SimilarAyahPassageCard(
      role: SimilarAyahPassageRole.target,
      label: context.l10n.similarAyahTrainerTarget,
      passage: target.ayah,
      spans: comparison.left,
    ),
    const SizedBox(height: AppSpacing.md),
    SimilarAyahPassageCard(
      role: SimilarAyahPassageRole.other,
      label: context.l10n.similarAyahTrainerOther,
      passage: other.ayah,
      spans: comparison.right,
    ),
    if (other.previous != null) ...[
      const SizedBox(height: AppSpacing.md),
      SimilarAyahPassageCard(
        role: SimilarAyahPassageRole.previous,
        label: context.l10n.similarAyahTrainerPrevious,
        passage: other.previous!,
      ),
    ],
    if (other.previous == null) Text(context.l10n.similarAyahTrainerNoPrevious),
    const SizedBox(height: AppSpacing.md),
    const SimilarAyahDiffLegend(),
    const SizedBox(height: AppSpacing.lg),
    AppButton(
      label: context.l10n.similarAyahTrainerStart,
      icon: TaliaIcons.hifz,
      onPressed: () =>
          context.read<SimilarAyahTrainerCubit>().startPractice(),
    ),
  ];
}

/// Compact pair orientation above the comparison cards.
final class _PairSummaryHeader extends StatelessWidget {
  const _PairSummaryHeader({required this.target, required this.other});
  final Ayah target;
  final Ayah other;

  @override
  Widget build(BuildContext context) {
    final accent = context.tokens.accent;
    return Row(
      children: [
        Expanded(
          child: _RefChip(
            label: similarAyahLabel(
              context,
              target.surahId,
              target.numberInSurah,
            ),
            highlighted: true,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Icon(TaliaIcons.swapHorizontal, size: 18, color: accent),
        ),
        Expanded(
          child: _RefChip(
            label: similarAyahLabel(
              context,
              other.surahId,
              other.numberInSurah,
            ),
            highlighted: false,
          ),
        ),
      ],
    );
  }
}

final class _RefChip extends StatelessWidget {
  const _RefChip({required this.label, required this.highlighted});
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color =
        (highlighted ? context.colorScheme.primary : context.colorScheme.tertiary)
            .withValues(alpha: 0.10);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Text(
        label,
        style: AppTypography.titleSmall.copyWith(
          color: context.colorScheme.onSurface,
        ),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

final class _Retry extends StatelessWidget {
  const _Retry({this.pair});
  final SimilarAyahReferencePair? pair;
  @override
  Widget build(BuildContext context) => ErrorStateWidget(
    message: context.l10n.similarAyahTrainerFailed,
    retryLabel: context.l10n.similarAyahTrainerTryAgain,
    onRetry: () async {
      final cubit = context.read<SimilarAyahTrainerCubit>();
      final selected = pair;
      if (selected == null) {
        await cubit.retry();
      } else {
        await cubit.chooseReference(selected);
      }
    },
  );
}
