import 'package:material_ui/material_ui.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart' as qcf;
// ignore: implementation_imports
import 'package:qcf_quran_plus/src/widgets/bsmallah_widget.dart' as qcf_widgets;

import '../../../../core/extensions/context_extensions.dart';

import '../../../../core/accessibility/clarity_mode.dart';
import 'mushaf_zoomable_page.dart';
import 'quran_page_font_guard.dart';

/// The reader's guarded QCF leaf, shared by the standalone spread prototype.
class AppQuranPageContent extends StatelessWidget {
  AppQuranPageContent({
    super.key,
    required this.page,
    required this.pageController,
    required this.highlights,
    required this.isDarkMode,
    required this.basmallahBuilder,
    this.onZoomChanged,
    this.onLongPress,
    this.surahHeaderBuilder,
    this.ayahStyle,
    this.isTajweed = true,
  }) {
    RangeError.checkValueInInterval(page.pageNumber, 1, 604, 'pageNumber');
  }

  final qcf.QuranPage page;
  final PageController pageController;
  final List<qcf.HighlightVerse> highlights;
  final bool isDarkMode;
  final bool isTajweed;
  final ValueChanged<bool>? onZoomChanged;
  final void Function(int, int, LongPressStartDetails)? onLongPress;
  final Widget Function(BuildContext, int)? surahHeaderBuilder;
  final Widget Function(BuildContext, int) basmallahBuilder;
  final TextStyle? ayahStyle;

  @override
  Widget build(BuildContext context) => QuranPageFontGuard(
    key: ValueKey('page_font_${page.pageNumber}'),
    pageNumber: page.pageNumber,
    isDark: isDarkMode,
    child: RepaintBoundary(
      child: SystemTextScale(
        child: MushafZoomablePage(
          onZoomChanged: onZoomChanged,
          child: qcf.QuranSinglePageWidget(
            key: ValueKey('page_content_${page.pageNumber}'),
            page: page,
            pageIndex: page.pageNumber,
            pageController: pageController,
            highlights: highlights,
            isDark: isDarkMode,
            isTajweed: isTajweed,
            onLongPress: onLongPress,
            surahHeaderBuilder: surahHeaderBuilder,
            basmallahBuilder: basmallahBuilder,
            ayahStyle: ayahStyle,
          ),
        ),
      ),
    ),
  );
}

/// Limits ambient QCF sizing to one spread pane; normal reader sizing is intact.
class QuranPagePaneViewport extends StatelessWidget {
  const QuranPagePaneViewport({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
        throw FlutterError('A Quran pane requires finite width and height.');
      }
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(size: constraints.biggest),
        child: child,
      );
    },
  );
}

/// Keeps structural surah-header handling identical in reader and profile
/// harness.
///
/// The qcf package's own [qcf.SurahHeaderWidget] reads Flutter's `Theme.of`,
/// which — inside this app's material_ui-forked tree — resolves to Flutter's
/// fallback light theme (`#1D1B20` ink) in every brightness. That is
/// invisible on dark and OLED pages, so the app renders the banner itself
/// with the active theme's ink.
Widget Function(BuildContext, int) structuralSurahHeaderBuilder(
  Widget Function(BuildContext, int)? customBuilder,
) => (context, surahNumber) =>
    customBuilder?.call(context, surahNumber) ??
    _SurahNameBanner(surahNumber);

/// Keeps structural basmallah handling identical in reader and profile harness.
///
/// [tajweed] mirrors the page's tajweed setting: the QCF basmallah font is a
/// COLR color font whose glyphs paint from the font's embedded palette
/// (dark ink + tajweed colors) and ignore the text style color, so on dark
/// pages it is recolored exactly the way [qcf.QuranLine] recolors ayah lines.
Widget Function(BuildContext, int) structuralBasmallahBuilder(
  Widget Function(BuildContext, int)? customBuilder, {
  bool tajweed = true,
}) => (context, surahNumber) {
  if (surahNumber == 1 || surahNumber == 9) {
    return const SizedBox.shrink();
  }
  return KeyedSubtree(
    key: ValueKey('app_structural_basmallah_$surahNumber'),
    child:
        customBuilder?.call(context, surahNumber) ??
        _ThemeAwareBasmallah(surahNumber: surahNumber, tajweed: tajweed),
  );
};

/// Surah name calligram on the decorative banner, painted with the app ink.
class _SurahNameBanner extends StatelessWidget {
  const _SurahNameBanner(this.surahNumber);

  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    // Mirrors the qcf package's responsive banner layout so the calligram
    // stays centered in the frame across screen sizes.
    return LayoutBuilder(
      builder: (context, constraints) {
        final double headerWidth = constraints.maxWidth * 0.9;
        final double dynamicFontSize = headerWidth * 0.085;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          width: double.infinity,
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image(
                image: const AssetImage(
                  'assets/surah_banner.png',
                  package: 'qcf_quran_plus',
                ),
                width: headerWidth,
                fit: BoxFit.contain,
              ),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  text: '$surahNumber',
                  style: qcf.QuranTextStyles.surahHeaderStyle(
                    fontSize: dynamicFontSize,
                    color: context.tokens.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Basmallah whose dark-mode colors match the surrounding ayah lines.
class _ThemeAwareBasmallah extends StatelessWidget {
  const _ThemeAwareBasmallah({required this.surahNumber, required this.tajweed});

  final int surahNumber;
  final bool tajweed;

  /// The same channel-inversion filter [qcf.QuranLine] applies to ayah text
  /// on dark pages with tajweed enabled (RGB inverted, alpha kept).
  static const ColorFilter _darkTajweedInversion = ColorFilter.matrix([
    -1, 0, 0, 0, 255, //
    0, -1, 0, 0, 255, //
    0, 0, -1, 0, 255, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final Widget basmallah = qcf_widgets.BasmallahWidget(surahNumber);
    if (!context.isDark) return basmallah;
    return ColorFiltered(
      colorFilter: tajweed
          ? _darkTajweedInversion
          : const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      child: basmallah,
    );
  }
}
