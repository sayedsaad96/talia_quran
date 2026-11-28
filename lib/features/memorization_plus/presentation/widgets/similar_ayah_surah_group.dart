import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/similar_ayah_reference_pair.dart';
import 'similar_ayah_label.dart';
import 'similar_ayah_pair_card.dart';

/// A browsing group: one target surah with the pairs that start from it.
final class SimilarAyahSurahGroupData {
  const SimilarAyahSurahGroupData({
    required this.surahId,
    required this.pairs,
  });

  final int surahId;
  final List<SimilarAyahReferencePair> pairs;
}

/// Groups browsing pairs by their target surah, ordered by surah id; the
/// approved index order is preserved inside each group.
List<SimilarAyahSurahGroupData> groupBrowsingBySurah(
  List<SimilarAyahReferencePair> pairs,
) {
  final groups = <int, List<SimilarAyahReferencePair>>{};
  for (final pair in pairs) {
    (groups[pair.targetSurahId] ??= []).add(pair);
  }
  final ids = groups.keys.toList()..sort();
  return [
    for (final id in ids)
      SimilarAyahSurahGroupData(
        surahId: id,
        pairs: List.unmodifiable(groups[id]!),
      ),
  ];
}

/// Surah heading (name + passage count) followed by its pair cards.
final class SimilarAyahSurahGroup extends StatelessWidget {
  const SimilarAyahSurahGroup({
    super.key,
    required this.group,
    required this.onPairTap,
  });

  final SimilarAyahSurahGroupData group;
  final void Function(SimilarAyahReferencePair pair) onPairTap;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                similarAyahSurahName(context, group.surahId),
                style: AppTypography.titleSmall.copyWith(
                  color: context.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              context.l10n.similarAyahSurahGroupCount(group.pairs.length),
              style: AppTypography.labelMedium.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      for (final pair in group.pairs)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: SimilarAyahPairCard(
            targetSurahId: pair.targetSurahId,
            targetAyahNumber: pair.targetAyahNumber,
            otherSurahId: pair.otherSurahId,
            otherAyahNumber: pair.otherAyahNumber,
            onTap: () => onPairTap(pair),
          ),
        ),
    ],
  );
}
