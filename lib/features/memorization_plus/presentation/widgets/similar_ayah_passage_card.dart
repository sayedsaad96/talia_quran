import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/icons/talia_icons.dart';
import '../../../../core/memorization/similar_ayah/ayah_comparison_aligner.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import 'similar_ayah_label.dart';

/// Which side of the comparison a passage card represents; drives the badge
/// tint. `previous` renders subdued because it is context, not the comparison.
enum SimilarAyahPassageRole { target, other, previous }

/// One passage of the comparison: role badge, reference, and the ayah text
/// with difference spans highlighted. The Quranic text is rendered verbatim;
/// spans only color existing substrings and never alter the text.
final class SimilarAyahPassageCard extends StatelessWidget {
  const SimilarAyahPassageCard({
    super.key,
    required this.role,
    required this.label,
    required this.passage,
    this.spans,
  });

  final SimilarAyahPassageRole role;
  final String label;
  final Ayah passage;

  /// Exact-source spans from `AyahComparisonAligner`; null renders plain text.
  final List<AyahComparisonSpan>? spans;

  @override
  Widget build(BuildContext context) {
    final displaySpans =
        spans ??
        const AyahComparisonAligner()
            .align(leftText: passage.text, rightText: passage.text)
            .left;
    final subdued = role == SimilarAyahPassageRole.previous;
    return AppCard(
      color: subdued ? context.colorScheme.surfaceContainerHighest : null,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RoleBadge(role: role, label: label),
          const SizedBox(height: AppSpacing.sm),
          Text(
            similarAyahLabel(context, passage.surahId, passage.numberInSurah),
            style: subdued
                ? AppTypography.bodyMedium.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  )
                : AppTypography.titleSmall.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: passage.text,
            child: ExcludeSemantics(
              child: RichText(
                textDirection: TextDirection.rtl,
                textScaler: MediaQuery.textScalerOf(context),
                text: TextSpan(
                  style: _verseStyle(context, subdued),
                  children: _textSpans(context, displaySpans, subdued),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _verseStyle(BuildContext context, bool subdued) =>
      subdued
          ? AppTypography.quranSmall.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            )
          : AppTypography.quranVerse.copyWith(
              color: context.colorScheme.onSurface,
            );

  List<TextSpan> _textSpans(
    BuildContext context,
    List<AyahComparisonSpan> spans,
    bool subdued,
  ) {
    if (subdued) {
      return [TextSpan(text: passage.text)];
    }
    final error = context.colorScheme.error;
    return [
      for (final span in spans)
        TextSpan(
          text: passage.text.substring(span.start, span.end),
          style: span.status == AyahComparisonSpanStatus.different
              ? TextStyle(
                  color: error,
                  backgroundColor: error.withValues(alpha: 0.12),
                )
              : null,
        ),
    ];
  }
}

final class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role, required this.label});
  final SimilarAyahPassageRole role;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = switch (role) {
      SimilarAyahPassageRole.target => context.colorScheme.primary,
      SimilarAyahPassageRole.other => context.colorScheme.tertiary,
      SimilarAyahPassageRole.previous => context.colorScheme.onSurfaceVariant,
    };
    final icon = switch (role) {
      SimilarAyahPassageRole.target => TaliaIcons.target,
      SimilarAyahPassageRole.other => TaliaIcons.swapHorizontal,
      SimilarAyahPassageRole.previous => TaliaIcons.history,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelLarge.copyWith(color: color),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
