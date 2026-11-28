import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import 'similar_ayah_label.dart';

/// Tap target for one similar-ayah pair: the primary reference, the paired
/// reference beneath it, an optional repeat-count badge for history rows, and
/// a direction-aware chevron. References never show raw `surah:ayah` keys.
final class SimilarAyahPairCard extends StatelessWidget {
  const SimilarAyahPairCard({
    super.key,
    required this.targetSurahId,
    required this.targetAyahNumber,
    required this.otherSurahId,
    required this.otherAyahNumber,
    this.onTap,
    this.count,
  });

  final int targetSurahId;
  final int targetAyahNumber;
  final int otherSurahId;
  final int otherAyahNumber;
  final VoidCallback? onTap;

  /// Review-history repeat count; null for curated browsing pairs.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final accent = context.tokens.accent;
    final muted = context.colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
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
            child: Icon(TaliaIcons.swapHorizontal, size: 20, color: accent),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  similarAyahLabel(context, targetSurahId, targetAyahNumber),
                  style: AppTypography.titleMedium.copyWith(
                    color: context.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(TaliaIcons.swapHorizontal, size: 14, color: muted),
                    const SizedBox(width: AppSpacing.iconTextGap),
                    Flexible(
                      child: Text(
                        similarAyahLabel(context, otherSurahId, otherAyahNumber),
                        style: AppTypography.bodyMedium.copyWith(color: muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (count != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _RepeatBadge(count: count!),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            context.isArabic
                ? TaliaIcons.chevronBack
                : TaliaIcons.chevronForward,
            size: 18,
            color: muted,
          ),
        ],
      ),
    );
  }
}

final class _RepeatBadge extends StatelessWidget {
  const _RepeatBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Text(
        context.l10n.similarAyahTrainerCount(count),
        style: AppTypography.labelMedium.copyWith(color: color),
      ),
    );
  }
}
