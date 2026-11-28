import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart' as qcf;
// ignore: implementation_imports
import 'package:qcf_quran_plus/src/services/get_page.dart';
import 'package:talia_quran/core/accessibility/clarity_mode.dart';
import 'package:talia_quran/core/theme/app_colors.dart';
import 'package:talia_quran/core/theme/app_theme.dart';
import 'package:talia_quran/features/quran/presentation/widgets/app_quran_page_content.dart';
import 'package:talia_quran/features/quran/domain/services/quran_page_order_policy.dart';
import 'package:talia_quran/features/quran/presentation/widgets/app_quran_page_view.dart';
import 'package:talia_quran/features/quran/presentation/widgets/quran_page_font_guard.dart';

void main() {
  testWidgets(
    'default structural builders keep the header and basmallah visible in '
    'dark mode',
    (tester) async {
      // The qcf package's own widgets read Flutter's Theme.of, which falls
      // back to a light theme (dark ink) inside the material_ui-forked tree;
      // the view must supply theme-aware structural builders by default.
      final controller = PageController();
      final view = AppQuranPageView(
        pageController: controller,
        highlights: const [],
        isDarkMode: true,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                view.surahHeaderBuilder!(context, 2),
                view.basmallahBuilder(context, 2),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final header = tester.widget<RichText>(find.byType(RichText).first);
      expect(header.text.style?.color, AppColors.darkTextPrimary);

      final filters = tester
          .widgetList<ColorFiltered>(find.byType(ColorFiltered))
          .toList();
      expect(filters, hasLength(1));
    },
  );

  testWidgets(
    'structural basmalah is absent for Al-Fatihah, present for Al-Baqarah, '
    'and absent for At-Tawbah',
    (tester) async {
      final builderCalls = <int>[];
      final controller = PageController();
      final view = AppQuranPageView(
        pageController: controller,
        highlights: const [],
        quranPagesCount: 604,
        isDarkMode: false,
        basmallahBuilder: (context, surahNumber) {
          builderCalls.add(surahNumber);
          return SizedBox(key: ValueKey('custom_basmallah_$surahNumber'));
        },
      );

      Future<({int appMarkers, int customMarkers})> pumpSurah(
        int surahNumber,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => view.basmallahBuilder(context, surahNumber),
            ),
          ),
        );
        return (
          appMarkers: find
              .byKey(ValueKey('app_structural_basmallah_$surahNumber'))
              .evaluate()
              .length,
          customMarkers: find
              .byKey(ValueKey('custom_basmallah_$surahNumber'))
              .evaluate()
              .length,
        );
      }

      final fatihah = await pumpSurah(1);
      expect(fatihah.appMarkers, 0);
      expect(fatihah.customMarkers, 0);
      expect(builderCalls, isEmpty);

      final baqarah = await pumpSurah(2);
      expect(baqarah.appMarkers, 1);
      expect(baqarah.customMarkers, 1);
      expect(builderCalls, [2]);

      final tawbah = await pumpSurah(9);
      expect(tawbah.appMarkers, 0);
      expect(tawbah.customMarkers, 0);
      expect(builderCalls, [2]);

      controller.dispose();
    },
  );

  testWidgets('maps kids visual pages to canonical Quran page callbacks', (
    tester,
  ) async {
    final controller = PageController();
    final changedPages = <int>[];
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: AppQuranPageView(
          pageController: controller,
          highlights: const [],
          isDarkMode: false,
          pageOrder: QuranPageOrderPolicy.kidsFatihahFirstReverse,
          onPageChanged: changedPages.add,
        ),
      ),
    );

    final pageViewFinder = find.byType(PageView);
    final pageView = tester.widget<PageView>(pageViewFinder);
    final delegate = pageView.childrenDelegate as SliverChildBuilderDelegate;
    final pageViewContext = tester.element(pageViewFinder);
    final firstPage = delegate.builder(pageViewContext, 0)!;
    final secondPage = delegate.builder(pageViewContext, 1)!;

    final firstContent = _singlePageContent(firstPage, pageViewContext);
    final secondContent = _singlePageContent(secondPage, pageViewContext);
    expect(firstContent.guard.pageNumber, 1);
    expect(firstContent.quranPage.pageIndex, 1);
    expect(firstContent.quranPage.page.pageNumber, 1);
    expect(secondContent.guard.pageNumber, 604);
    expect(secondContent.quranPage.pageIndex, 604);
    expect(secondContent.quranPage.page.pageNumber, 604);

    final pages = GetPage()..getQuran(604);
    final canonicalLastPage = pages.staticPages[603];
    expect(
      secondContent.quranPage.page.ayahs.map((ayah) => ayah.id),
      canonicalLastPage.ayahs.map((ayah) => ayah.id),
    );

    final firstTurn = controller.animateToPage(
      1,
      duration: const Duration(milliseconds: 50),
      curve: Curves.linear,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await firstTurn;
    final secondTurn = controller.animateToPage(
      2,
      duration: const Duration(milliseconds: 50),
      curve: Curves.linear,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await secondTurn;

    expect(changedPages, [604, 603]);
  });

  testWidgets('Mushaf page keeps the system text scale under clarity', (
    tester,
  ) async {
    final controller = PageController();
    addTearDown(controller.dispose);
    double? barScale;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.1)),
        child: ClarityTextScaleScope(
          on: true,
          child: MaterialApp(
            home: AppQuranPageView(
              pageController: controller,
              highlights: const [],
              isDarkMode: false,
              topBar: Builder(
                builder: (context) {
                  barScale = MediaQuery.textScalerOf(context).scale(1);
                  return const SizedBox(height: 10);
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(barScale, kClarityTextScale);

    // The font guard shows a placeholder until the QCF font loads, so mount
    // the real per-page subtree the view builds under the same clarity scope.
    final pageView = tester.widget<PageView>(find.byType(PageView));
    final delegate = pageView.childrenDelegate as SliverChildBuilderDelegate;
    final built = delegate.builder(tester.element(find.byType(PageView)), 0)!;
    final content =
        ((built as Column).children.last as Expanded).child
            as AppQuranPageContent;
    final guard =
        content.build(tester.element(find.byType(PageView)))
            as QuranPageFontGuard;
    final scaled = guard.child as RepaintBoundary;
    double? pageScale;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.1)),
        child: ClarityTextScaleScope(
          on: true,
          child: MaterialApp(home: scaled),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    final page = find.byType(qcf.QuranSinglePageWidget);
    expect(page, findsOneWidget);
    pageScale = MediaQuery.textScalerOf(tester.element(page)).scale(1);
    expect(pageScale, 1.1);
  });

  testWidgets('uses canonical order by default for adult readers', (
    tester,
  ) async {
    final controller = PageController();
    final changedPages = <int>[];
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: AppQuranPageView(
          pageController: controller,
          highlights: const [],
          isDarkMode: false,
          onPageChanged: changedPages.add,
        ),
      ),
    );

    final turn = controller.animateToPage(
      1,
      duration: const Duration(milliseconds: 50),
      curve: Curves.linear,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await turn;

    expect(changedPages, [2]);
  });
}

({QuranPageFontGuard guard, qcf.QuranSinglePageWidget quranPage})
_singlePageContent(Widget page, BuildContext context) {
  final column = page as Column;
  final expanded = column.children.single as Expanded;
  final guard =
      (expanded.child as AppQuranPageContent).build(context)
          as QuranPageFontGuard;
  final repaintBoundary = guard.child as RepaintBoundary;
  final scale = repaintBoundary.child as SystemTextScale;
  final zoomablePage = scale.child as MushafZoomablePage;
  return (
    guard: guard,
    quranPage: zoomablePage.child as qcf.QuranSinglePageWidget,
  );
}
