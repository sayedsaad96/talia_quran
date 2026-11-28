import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talia_quran/core/theme/app_colors.dart';
import 'package:talia_quran/core/theme/app_theme.dart';
import 'package:talia_quran/features/quran/presentation/widgets/app_quran_page_content.dart';

void main() {
  Widget harness(ThemeData theme, Widget Function(BuildContext) build) =>
      MaterialApp(
        theme: theme,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(builder: build),
        ),
      );

  group('structuralSurahHeaderBuilder', () {
    testWidgets('paints the surah calligram with the dark theme ink', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          AppTheme.dark,
          (context) => structuralSurahHeaderBuilder(null)(context, 2),
        ),
      );
      await tester.pump();

      final richTexts = tester
          .widgetList<RichText>(find.byType(RichText))
          .toList();
      expect(richTexts, isNotEmpty);
      expect(
        richTexts.first.text.style?.color,
        AppColors.darkTextPrimary,
        reason: 'the calligram must stay visible on dark pages',
      );
    });

    testWidgets('paints the surah calligram with the light theme ink', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          AppTheme.light,
          (context) => structuralSurahHeaderBuilder(null)(context, 2),
        ),
      );
      await tester.pump();

      final richTexts = tester
          .widgetList<RichText>(find.byType(RichText))
          .toList();
      expect(richTexts, isNotEmpty);
      expect(richTexts.first.text.style?.color, AppColors.lightTextPrimary);
    });

    testWidgets('uses a custom builder when provided', (tester) async {
      await tester.pumpWidget(
        harness(
          AppTheme.dark,
          (context) => structuralSurahHeaderBuilder(
            (context, surahNumber) => const KeyedSubtree(
              key: ValueKey('custom_header'),
              child: SizedBox.shrink(),
            ),
          )(context, 2),
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('custom_header')), findsOneWidget);
      expect(find.byType(RichText), findsNothing);
    });
  });

  group('structuralBasmallahBuilder', () {
    testWidgets('recolors the basmallah like ayah lines on dark pages', (
      tester,
    ) async {
      // The QCF basmallah is a COLR color font: its embedded palette paints
      // dark ink regardless of the text style color, so the dark page must
      // apply the same inversion filter QuranLine uses for tajweed text.
      const inverted = ColorFilter.matrix([
        -1, 0, 0, 0, 255, //
        0, -1, 0, 0, 255, //
        0, 0, -1, 0, 255, //
        0, 0, 0, 1, 0, //
      ]);

      await tester.pumpWidget(
        harness(
          AppTheme.dark,
          (context) => structuralBasmallahBuilder(null)(context, 2),
        ),
      );
      await tester.pump();

      final filters = tester
          .widgetList<ColorFiltered>(find.byType(ColorFiltered))
          .toList();
      expect(filters, hasLength(1));
      expect(filters.single.colorFilter, inverted);
    });

    testWidgets('flattens the basmallah to white when tajweed is off', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          AppTheme.dark,
          (context) => structuralBasmallahBuilder(null, tajweed: false)(
            context,
            2,
          ),
        ),
      );
      await tester.pump();

      final filters = tester
          .widgetList<ColorFiltered>(find.byType(ColorFiltered))
          .toList();
      expect(filters, hasLength(1));
      expect(
        filters.single.colorFilter,
        const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      );
    });

    testWidgets('keeps the package basmallah untouched on light pages', (
      tester,
    ) async {
      await tester.pumpWidget(
        harness(
          AppTheme.light,
          (context) => structuralBasmallahBuilder(null)(context, 2),
        ),
      );
      await tester.pump();

      expect(find.byType(ColorFiltered), findsNothing);
    });

    testWidgets('omits the basmallah for Al-Fatihah and At-Tawbah', (
      tester,
    ) async {
      for (final surah in [1, 9]) {
        await tester.pumpWidget(
          harness(
            AppTheme.dark,
            (context) => structuralBasmallahBuilder(null)(context, surah),
          ),
        );
        await tester.pump();
        expect(find.byType(ColorFiltered), findsNothing);
        expect(find.byType(Text), findsNothing);
      }
    });
  });
}
