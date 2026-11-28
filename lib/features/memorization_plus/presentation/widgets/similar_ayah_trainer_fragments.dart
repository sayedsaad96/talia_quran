import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_widgets.dart';

/// Trainer-wide honesty note: comparison and review only, never a recitation
/// assessment. Rendered once above every trainer list view.
final class SimilarAyahTrainerInfoBanner extends StatelessWidget {
  const SimilarAyahTrainerInfoBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: context.colorScheme.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    ),
    child: Row(
      children: [
        Icon(TaliaIcons.info, size: 18, color: context.colorScheme.primary),
        const SizedBox(width: AppSpacing.iconTextGap),
        Expanded(
          child: Text(
            context.l10n.similarAyahTrainerMachineNote,
            style: AppTypography.bodySmall.copyWith(
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Legend for the difference highlighting: a highlighted-word sample next to
/// the explanation text.
final class SimilarAyahDiffLegend extends StatelessWidget {
  const SimilarAyahDiffLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final error = context.colorScheme.error;
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: error.withValues(alpha: 0.12),
            border: Border.all(color: error.withValues(alpha: 0.45)),
            borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
          ),
        ),
        const SizedBox(width: AppSpacing.iconTextGap),
        Expanded(
          child: Text(
            context.l10n.similarAyahDiffLegend,
            style: AppTypography.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-screen notice (gate, missing index, or empty) using the shared empty
/// state.
final class SimilarAyahTrainerNotice extends StatelessWidget {
  const SimilarAyahTrainerNotice({
    super.key,
    required this.message,
    required this.icon,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      EmptyStateWidget(message: message, icon: icon);
}

/// Practice-mode placeholder shown while the target passage is still hidden:
/// an eye-off mark, the recall instruction, and the reveal action.
final class SimilarAyahHiddenTargetCard extends StatelessWidget {
  const SimilarAyahHiddenTargetCard({super.key, required this.onReveal});

  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.primary;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(TaliaIcons.hide, size: 28, color: color),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            context.l10n.similarAyahTargetHidden,
            style: AppTypography.bodyLarge.copyWith(
              color: context.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            context.l10n.similarAyahTrainerPractice,
            style: AppTypography.bodySmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: context.l10n.similarAyahTrainerReveal,
            icon: TaliaIcons.show,
            onPressed: onReveal,
          ),
        ],
      ),
    );
  }
}
