## إضافة in_app_review لتقييم التطبيق

### السياق (Context)
المستخدم يريد تمكين التقييم الأصلي للتطبيق (نافذة جوجل بلاي/آبل داخلية) لرفع تقييم المتجر بكفاءة. حصة واجهات التقييم الأصلية صارمة لكل مستخدم، لذا الخطة المعتمدة (الخيار الموصى به الذي لم يُعترض عليه): **إظهار النافذة تلقائياً بعد لحظات إنجاز إيجابية مع سياسة تهدئة + زر "قيّم التطبيق" في الإعدادات** يفتح صفحة المتجر مباشرة (غير مقيّد بالحصة). Android يعمل فوراً؛ iOS سيتجهز بثابت `appStoreId` فارغ يُملأ لاحقاً.

### 1. الاعتمادية
- `pubspec.yaml`: إضافة `in_app_review: ^2.0.12` ثم `flutter pub get`.

### 2. ميزة جديدة `lib/features/app_review/` (تحاكي بنية `share_good`)
- `domain/entities/review_prompt_state.dart` — `ReviewPromptState { completedMoments, requestCount, lastRequestedAt? }`.
- `domain/services/review_prompt_policy.dart` — سياسة نقية (نفس نمط `share_prompt_policy.dart`):
  - لا طلب بعد 3 طلبات مدى الحياة (يتوافق مع حصص المتاجر السنوية).
  - لا طلب قبل إتمام 3 لحظات إنجاز (مستخدم متفاعل فقط).
  - بين الطلبات: تهدئة 90 يوماً.
- `domain/repositories/review_repository.dart` (abstract): `requestNativeReview()`, `openStorePage()`.
- `data/repositories/in_app_review_repository_impl.dart` — يلفّ `InAppReview.instance`: طلب التقييم يسبقه فحص `isAvailable()` ويُبتلع بصمت إن لم يتوفر؛ فتح صفحة المتجر عبر `AppConstants.androidApplicationId` على Android و`appStoreId` على iOS (يُتخطى مع سجل إذا كان فارغاً).
- `data/datasources/review_local_store.dart` — تخزين SharedPreferences بمفاتيح مسبوقة `app_review_` (نمط `share_good_local_store.dart`).
- `presentation/cubits/review_prompt_cubit.dart` — `onPositiveMoment()` (يسجّل اللحظة، يقيّم السياسة، يطلب عند الأهلية، الأخطاء لا تُعطّل الجلسة أبداً) و`rateFromSettings()` (فتح المتجر مباشرة).

### 3. ربط DI
- `lib/core/di/app_review_injection.dart` → `registerAppReview(getIt)` (store + repo + cubit بـ lazySingleton وdispose) ويُستدعى من `configureDependencies()` في `lib/core/di/injection.dart` بجانب استدعاءات الوحدات الأخرى.

### 4. نقاط الطلب التلقائي (نمط share_good: الصفحة تستدعي الكيوبت)
- `lib/features/memorization_plus/presentation/pages/v2_session_page.dart`: داخل listener لحالة `MSCompleted` (بعد فرع حوار الاحتفال) → مع حرس `getIt.isRegistered<ReviewPromptCubit>()` و`unawaited(...)`.
- `lib/features/khatmah/presentation/pages/khatmah_dashboard_page.dart`: عند `KhatmahWirdCompleted` → نفس الاستدعاء.

### 5. زر الإعدادات
- `RateAppTile` في `lib/features/settings/presentation/widgets/settings_info_tiles.dart` (نسخة من `ShareAppTile` بأيقونة `TaliaIcons.starFilled` الموجودة، ويستدعي `getIt<ReviewPromptCubit>().rateFromSettings()`).
- إدراجه في `about_settings_page.dart` بمجموعة "عن تالية" بعد `ShareAppTile` مع `SettingsDivider`.

### 6. التعريب
- إضافة `rateApp` و`rateAppSubtitle` إلى `lib/core/l10n/app_ar.arb` (القالب) و`app_en.arb` ثم `flutter gen-l10n` (تتحدث الملفات المولدة المحفوظة في المستودع). العنوان والوصف بمفاتيح تعريب — بلا نصوص مضمّنة.

### 7. الثوابت
- `lib/core/constants/app_constants.dart`: إضافة `iosAppStoreId = ''` مع تعليق يشرح مصدر القيمة من App Store Connect.

### 8. الاختبارات (قاعدة: كل ميزة تحتاج unit + widget tests)
- `test/features/app_review/domain/review_prompt_policy_test.dart` — مرآة `share_prompt_policy_test.dart`.
- `test/features/app_review/presentation/cubits/review_prompt_cubit_test.dart` — mocktail لـ `ReviewRepository` + `SharedPreferences.setMockInitialValues` لفحص: التسجيل، شروط الأهلية، تسجيل الطلب، فتح المتجر، ابتلاع الأخطاء.
- اختبار ويدجت لـ `RateAppTile` مع mock cubit مسجّل في getIt (مع تنظيف tearDown).

### التحقق (Verification)
1. `flutter pub get` ثم `flutter gen-l10n`.
2. `flutter analyze` — صفر مشاكل جديدة.
3. `flutter test test/features/app_review test/features/settings test/features/memorization_plus test/features/khatmah`.
4. ملاحظة صريحة: النافذة الأصلية لا يمكن التحقق منها محلياً — على Android تتطلب رفع الحزمة إلى Internal App Sharing/مسار اختبار داخلي، وعلى iOS تعمل على جهاز حقيقي فقط (لا TestFlight). سيُعلَّم سلوك الجهاز بأنه غير مُتحقق منه، والمنطق المُختبر هو السياسة والربط.

### ملفات رئيسية
جديد: `lib/features/app_review/**` (6 ملفات)، `lib/core/di/app_review_injection.dart`، اختباراته.
معدّل: `pubspec.yaml`، `injection.dart`، `v2_session_page.dart`، `khatmah_dashboard_page.dart`، `settings_info_tiles.dart`، `about_settings_page.dart`، `app_ar.arb`/`app_en.arb` + المولّدات، `app_constants.dart`.