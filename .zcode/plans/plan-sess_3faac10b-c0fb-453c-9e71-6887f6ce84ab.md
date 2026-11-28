# إعادة تنظيم واجهة صفحة المتشابهات (Similar Ayah Trainer)

## السياق

صفحة «تدريب المتشابهات» (`lib/features/memorization_plus/presentation/pages/similar_ayah_trainer_page.dart`) تعرض حالياً قوائم مسطحة بـ `Card`+`ListTile` خام، ملاحظة نصية عادية تتكرر في كل شاشة، و`CircularProgressIndicator` افتراضي — ولا تستفيد من نظام تصميم التطبيق (AppCard، SectionHeader، EmptyStateWidget، LoadingWidget، AppButton، AppSpacing، TaliaTokens). الهدف: عرض منظّم واحترافي **دون أي تغيير في منطق الـ Cubit أو البيانات** (تحسين عرض فقط)، مع الحفاظ على السياسة الدينية: نص القرآن يبقى كما هو حرفياً، وملاحظة «للمقارنة والمراجعة، وليست حكمًا على التلاوة» تظل ظاهرة دائماً.

بما أن سؤال التفضيلات لم يُجب عليه، سأعتمد الخيارات الموصى بها: **تجميع القائمة حسب السورة** + **مقارنة مكدسة** مع تمييز الفروق بلون وخلفية.

## التغييرات

### 1. ودجات جديدة في `lib/features/memorization_plus/presentation/widgets/`

- **`similar_ayah_pair_card.dart`** — `SimilarAyahPairCard`: AppCard قابل للنقر بصف: أيقونة `TaliaIcons.swapHorizontal` داخل دائرة ملوّنة (tokens.accent بشفافية)، ثم عمود: المرجع الأول (AppTypography.titleMedium) وسطر «⇄ المرجع الآخر» (bodyMedium بلون onSurfaceVariant)، وشارة عدد التكرار اختيارية (`similarAyahTrainerCount`) للسجل، وسهم › في النهاية.
- **`similar_ayah_surah_group.dart`** — رأس مجموعة سورة: اسم السورة (من `SurahNames` عبر دالة جديدة `similarAyahSurahName`) + عدد المواضع (مفتاح جمع جديد)، ثم بطاقات المجموعة. مع دالة خالصة `groupBrowsingBySurah(List<SimilarAyahReferencePair>)` ترتب حسب `targetSurahId` وتحافظ على ترتيب الفهرس الأصلي داخل كل مجموعة.
- **`similar_ayah_passage_card.dart`** — نقل `_PassageCard` الحالية إلى ودجة مشتركة مع تطويرها:
  - شارة (pill) بدل النص المدمج: أيقونة + «الموضع المقصود» بلون primary / «الموضع المتشابه» بلون tertiary / «الآية السابقة» بأسلوب هادئ؛ والمرجع (سورة، آية) في سطر مستقل — عبر `similarAyahLabel` الحالية (لا مفاتيح خام).
  - كلمات الفرق: لون `colorScheme.error` **+ خلفية** `error.withValues(alpha: 0.12)` وزوايا مستديرة، مع الحفاظ على `Semantics(label: نص الآية)` + `ExcludeSemantics` + RTL + textScaler كما هي.
- **مفتاح توضيحي** صغير أسفل المقارنة: نقطة ملونة + «الكلمات الملوّنة تختلف بين الموضعين» (مفتاح جديد).

### 2. إعادة بناء الشاشات في `similar_ayah_trainer_page.dart`

- شريط معلومات علوي موحّد (حاوية بلون primary بشفافية + أيقونة info) لملاحظة المقارنة — مرة واحدة بدل تكرار نصي.
- **القائمة الكاملة** (`_PairList`): قسم «سجل المراجعة» (SectionHeader + بطاقات بشارات التكرار)، ثم «متشابهات للمراجعة» مجمّعة حسب السورة برؤوس مجموعات. الحالات: تحميل → `LoadingWidget`، رسائل/بوابة → EmptyStateWidget بأيقونة، فارغ → EmptyStateWidget بمفتاح `similarAyahTrainerEmpty` الحالي.
- **قائمة مواضع الآية** (`_RelatedList`، تُفتح من ورقة خيارات الآية): بطاقة تلخيص أعلى بمرجع الآية المطلوبة + عنوان «متشابهات هذه الآية»، ثم بطاقات المواضع المتشابهة.
- **شاشة المقارنة/التدريب** (`_Practice`): رأس مختصر «المرجع ⇄ المرجع»، الآية السابقة بأسلوب هادئ، بطاقتا الموضعين بالشارات الملونة والمقارنة المكدسة، المفتاح التوضيحي، وزر `AppButton` أساسي «ابدأ التدريب». في وضع التدريب: بطاقة مقصود مخفي (أيقونة عين مشطوبة + `similarAyahTrainerPractice` الحالي) وزر كشف `similarAyahTrainerReveal`. زر رجوع الـ AppBar الحالي (`showPairs`) يبقى.
- تجاوز حدود المشروع (أقصى 500 سطر/ملف، 300 سطر/ودجة): توزيع الكود على الودجات الجديدة أعلاه.

### 3. الترجمة (`lib/core/l10n/app_ar.arb` + `app_en.arb` ثم gen-l10n)

مفاتيح جديدة (تقريبية): `similarAyahRelatedTitle` («متشابهات هذه الآية»)، `similarAyahSurahGroupCount` بصيغة جمع («{count} مواضع»/en «{count} passages»)، `similarAyahDiffLegend` («الكلمات الملوّنة تختلف بين الموضعين»)، `similarAyahTargetHidden` («الموضع المقصود مخفي — استدعه من ذاكرتك»). لا نصوص مضمّنة في الكود.

### 4. دالة مساعدة في `similar_ayah_label.dart`

إضافة `similarAyahSurahName(context, surahId)` (اسم السورة فقط، عربي/إنجليزي حسب اللغة) لإعادة الاستخدام في رؤوس المجموعات.

## الملفات

- **تعديل**: `lib/features/memorization_plus/presentation/pages/similar_ayah_trainer_page.dart`
- **تعديل**: `lib/features/memorization_plus/presentation/widgets/similar_ayah_label.dart`
- **إنشاء**: `similar_ayah_pair_card.dart`، `similar_ayah_surah_group.dart`، `similar_ayah_passage_card.dart` في نفس مجلد الودجات
- **تعديل**: `lib/core/l10n/app_ar.arb`، `app_en.arb` (وتوليد app_localizations)
- **تعديل**: `test/features/memorization_plus/presentation/pages/similar_ayah_trainer_page_test.dart`

## الاختبارات

تحديث اختبارات الصفحة الحالية لتطابق العرض الجديد مع الحفاظ على الضمانات الجوهرية:
- تسميات الدلالات «target body»/«other body» وعدم ظهور مفاتيخ `2:2` الخام أبداً.
- تحويل تأكيد النص المدمج «Target passage · …» إلى: شارة العنوان + المرجع كنصّين منفصلين.
- النقر على `SimilarAyahPairCard` بدل `ListTile`، وزر الكشف يبقى بنفس النص.
- إضافات: ظهور رؤوس مجموعات السور وعددها في القائمة، ظهور المفتاح التوضيحي في المقارنة، شارة عدد التكرار في السجل، بطاقة المقصود المخفي في وضع التدريب، اختبار عدم الفيض (overflow) يبقى كما هو.

## التحقق

1. `flutter gen-l10n` ثم `flutter analyze`.
2. `flutter test test/features/memorization_plus/` (صفحة + cubit).
3. فحص يدوي للوضعين الفاتح/الداكن وللنص العربي المكبّر (مغطّى أيضاً باختبار 320px/مقياس 1.7 الموجود).

## قيود مراعاة

- استيراد `package:material_ui/material_ui.dart` (المكتبة المفرَّعة) كما في بقية المشروع، وتجنب الاعتماد على `Theme.of` في ودجات أجنبية (مشكلة اللون الفاتح المعروفة) — استخدام `context.colorScheme` و`context.tokens` مباشرة.
- لا تعديل على الـ Cubit أو المسارات أو نقاط الدخول الثلاثة (ورقة الآية، جلسة التسميع، الإعدادات) — البنية والـ redirects كما هي.
