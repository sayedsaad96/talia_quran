## إضافة مشغّل قرآن إلى الويجت + تحسين المحتوى

### السياق
الويجت الحالي (صفوف صلاة/مراجعة/ورد/هجري) لا يوفر تشغيل التلاوة. سنضيف قسم مشغّل: زر تشغيل/إيقاف مؤقت يستأنف آخر تلاوة من موضعها المحفوظ (`AudioResumeStore`)، واسم القارئ يفتح نافذة الاختيار داخل التطبيق (تزامن كامل مع قارئ التطبيق وتبديل حي أثناء التشغيل)، وصف حي يعرض حالة الاستماع (السورة · الآية · القارئ). القسم يظهر في الويجت المتوسط والكبير فقط. التشغيل يمر تقنيًا بفتح سريع للتطبيق ثم يبدأ فورًا دون أي تنقل — يبقى المستخدم على الرئيسية.

### الجزء الأول — Dart

**1. لقطة الويجت (حقول إضافية، يبقى `schemaVersion` 1)** — `lib/core/home_widget/widget_snapshot.dart`:
- حقول جديدة اختيارية تُحذف من JSON عند غيابها: `playbackState` (`playing`/`paused`/`idle` — يُكتب فقط عند تفعيل القسم)، `playbackSurahId`، `playbackAyahNumber`، `playbackReciterName`، `showPlayback` (افتراضي true). عند idle: السورة/الآية = موضع الاستكمال من `AudioResumeStore.position`، وإلا تُحذف.

**2. تفضيل قسم جديد** — `widget_section_preferences.dart`: مفتاح `talia_widget_show_playback` مع getter `showPlayback`.

**3. مصدر اللقطة والبنّاء** — `widget_snapshot_source.dart` + `widget_snapshot_builder.dart`: المصدر يقرأ حالة المشغّل الحية (`ContinuousPlaybackState`، مع تجاهل طوابير الأطفال `isSurahQueue`) + موضع الاستكمال + اسم القارئ المترجم (`QuranReciterService.currentReciter`) ويمررها للبنّاء البوري.

**4. تحديث حي** — `home_widget_publisher.dart`: دالة `updatePlayback(...)` تدمج حقول التشغيل في `latestSnapshot` الحالية، تكتب عبر `_enqueue` (يحترم `_ready`/حاجز الحساب؛ يتخطى إن لم يكونوا جاهزين) ثم `requestUpdate`. Debounce صغير لدمج انتقالات الحالة المتلاحقة.
- تسجيل المستمع في `lib/core/di/home_widget_injection.dart`: `stateNotifier` للمشغّل + `currentReciter` للقارئ → `updatePlayback`.

**5. روابط النقر الجديدة** — `lib/core/router/widget_deep_link.dart`: إضافة `'/listen'` و`'/reciter'` إلى القائمة المسموحة. معالجتهما في `_openHomeWidget` في `lib/app.dart` (بنفس الحراس: أول استخدام/حساب/بالغ/ميزة):
- `/listen`: idle → `getIt<QuranContinuousPlayerService>().playSurah(resume.surahId, startAyah: resume.ayahNumber)` (بدون استكمال → الفاتحة)؛ paused → `resume()`؛ playing → `togglePlayPause()`. دون أي `router.go`.
- `/reciter`: البقاء على الرئيسية ثم فتح `ReciterSelectorSheet.show(context)` (الموجودة في `lib/features/quran/presentation/widgets/reciter_selector_sheet.dart`) — التبديل يمر عبر `QuranReciterService.setReciter` + `changeReciter` الموجودين.

**6. إعدادات الويجت** — `lib/features/settings/presentation/widgets/home_widget_options.dart`: مفتاح قسم المشغل (قاعدة "قسم واحد على الأقل" كما هي)، وتحديث المعاينة الحية لتُظهر الصف الجديد.

**7. اختبارات Dart**: JSON round-trip للحقول الجديدة، دمج/تسلسل `updatePlayback` مع حاجز الحساب، قراءة المصدر للحالة الحية وموضع الاستكمال، خرائط الديب لينك الجديدة، تفضيلات القسم.

### الجزء الثاني — Kotlin

**8. `WidgetSnapshotFormatter.kt`**: تحليل الحقول الجديدة إلى `WidgetRows` مع تحقق صارم كالسابق: `surahId` ضمن 1..114، اسم القارئ ضمن قائمة سماح جديدة `canonicalReciterNames` (16 قارئًا عربي/إنجليزي، تُضاف إلى اختبار العقد)، واسم السورة يُرسم من قوائم السور الكنسية الموجودة بالمعرف (بدون تمرير نص من Dart).

**9. `TaliaHomeWidgetProvider.kt` + التخطيطات**: صف المشغل في MEDIUM/LARGE: زر تشغيل/إيقاف (`ic_widget_play.xml`/`ic_widget_pause.xml` جديدتان) → `link(context, "listen")`، نص العنوان + السورة · الآية (أرقام عربية-هندية بالمنطق الحالي)، واسم القارئ → `link(context, "reciter")`. معرفات جديدة `widget_playback_*` في `talia_home_widget.xml` و`talia_home_widget_rtl.xml` وتخطيط المعاينة؛ التلوين تلقائي عبر `applyColors` بنفس موارد `widget_colors` (بما فيها Material You v31).

**10. `WidgetLayoutPolicy.kt`**: MEDIUM/LARGE يتضمنان صف المشغل؛ SMALL كما هو.

**11. السلاسل**: `values/widget_strings.xml` + `values-ar` (استكمال التلاوة / تشغيل التلاوة / جارية / متوقفة).

**12. اختبار العقد** `test/core/home_widget/widget_native_contract_test.dart`: مرآة قائمة القوارئ + المعرفات + الإجراءات الجديدة ("listen"/"reciter").

### التحقق
1. `flutter analyze`
2. `flutter test test/core/home_widget test/core/services test/core/router` (اختبار العقد يقرأ مصدر Kotlin وقت البناء فيلتقط أي عدم تزامن)
3. تحقق تشغيلي يدوي على الجهاز: تثبيت، إضافة الويجت، لمس زر التشغيل (استكمال من آخر موضع)، لمس اسم القارئ (نافذة الاختيار)، مراقبة تحديث الصف أثناء التشغيل — يبقى هذا غير مُتحقق محليًا نظرًا لمساحة القرص (6.7GB)؛ سأشغّل ما يمكن إن سمحت المساحة.