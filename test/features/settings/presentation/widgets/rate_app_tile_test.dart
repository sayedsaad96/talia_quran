import 'package:material_ui/material_ui.dart';
import 'package:talia_quran/core/di/injection.dart';
import 'package:talia_quran/core/l10n/app_localizations.dart';
import 'package:talia_quran/core/l10n/talia_localization_delegates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talia_quran/features/app_review/presentation/cubits/review_prompt_cubit.dart';
import 'package:talia_quran/features/settings/presentation/widgets/settings_info_tiles.dart';

class MockReviewPromptCubit extends Mock implements ReviewPromptCubit {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MockReviewPromptCubit cubit;

  setUp(() {
    cubit = MockReviewPromptCubit();
    when(() => cubit.rateFromSettings()).thenAnswer((_) async {});
    getIt.registerSingleton<ReviewPromptCubit>(cubit);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpTile(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: taliaLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox.expand(child: Center(child: RateAppTile(isDark: false))),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('tapping the tile asks the review cubit for the store page', (
    tester,
  ) async {
    await pumpTile(tester);

    await tester.tap(find.byType(RateAppTile));
    await tester.pumpAndSettle();

    verify(() => cubit.rateFromSettings()).called(1);
  });

  testWidgets('the tile shows the localized title and subtitle', (
    tester,
  ) async {
    await pumpTile(tester);

    expect(find.text('Rate Talia App'), findsOneWidget);
    expect(
      find.text('Your rating helps us improve the memorization experience'),
      findsOneWidget,
    );
  });
}
