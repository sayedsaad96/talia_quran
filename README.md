<div align="center">
  <img src="assets/images/logo_new.png" alt="تالية — Talia Quran" width="144" />

  # تالية — Talia Quran

  **تطبيق متكامل لقراءة القرآن الكريم وحفظه ومراجعته والأذكار ومواقيت الصلاة — يعمل دون اتصال أولًا، باللغة العربية (RTL) كلغة أساسية مع دعم الإنجليزية.**

  **Offline-first Quran reading, memorization, prayer, and azkar companion — Arabic (RTL) primary with full English support.**

  [![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.44.0-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-%5E3.12.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![Version](https://img.shields.io/badge/Version-1.0.5%2B6-1A6B5A?style=for-the-badge)](pubspec.yaml)
  [![Database](https://img.shields.io/badge/Local_DB-Isar_3.4.1-0F766E?style=for-the-badge)](pubspec.yaml)
  [![Architecture](https://img.shields.io/badge/Architecture-Clean_%2B_Cubit-2E7D32?style=for-the-badge)](#technical-architecture)

  [العربية](#arabic) • [English](#english) • [لقطات الشاشة](#screenshots)
</div>

---

<a id="screenshots"></a>

<div align="center">

### لقطات حقيقية من التطبيق • Screenshots

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/home.png" width="195" alt="الشاشة الرئيسية في تالية" /><br />
      <b>الشاشة الرئيسية</b><br /><sub>Home — daily wird, prayer & streaks</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/quran-reader.png" width="195" alt="قارئ المصحف بتلوين التجويد في الوضع الداكن" /><br />
      <b>قارئ المصحف</b><br /><sub>Mushaf reader — Tajweed colors, dark mode</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/azkar.png" width="195" alt="تبويب الأذكار بأذكار المساء" /><br />
      <b>الأذكار</b><br /><sub>Azkar — evening azkar & smart wird</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/kids-home.png" width="195" alt="عالم الأطفال في تالية" /><br />
      <b>عالم الأطفال</b><br /><sub>Kids world — missions & islands</sub>
    </td>
  </tr>
</table>

<sub>لقطات من تشغيل فعلي للنسخة 1.0.5+6 على محاكي أندرويد، مصغّرة للعرض في هذا الملف. • Captured from a live run of 1.0.5+6 on an Android emulator, resized for this page.</sub>

</div>

---

<a id="arabic"></a>

<div dir="rtl">

## العربية

**تالية** تطبيق Flutter يعمل **دون اتصال أولًا (Offline-First)** لقراءة المصحف الشريف، ودراسة الآيات، والحفظ والمراجعة بالتكرار المتباعد وفحص التلاوة الصوتي، وإدارة الختمة، ومتابعة مواقيت الصلاة والأذكار والمواسم الهجرية، مع مسار مخصّص للأطفال ولوحة متابعة للأسرة. المزامنة السحابية عبر Supabase اختيارية بالكامل؛ ومن دونها تبقى جميع البيانات محليًا على الجهاز.

> التنقّل الرئيسي يضم خمسة تبويبات متكيّفة حسب حجم الشاشة (شريط سفلي للهواتف و`NavigationRail` للشاشات العريضة): **الرئيسية**، **القرآن**، **الحفظ**، **الأذكار**، و**تقدمي**، مع مشغّل تلاوة مصغّر ثابت أسفل الشاشة.

**التنقّل السريع:** [لقطات الشاشة](#screenshots) • [ما الجديد في 1.0.5+6](#ar-whats-new) • [المزايا الأساسية](#ar-features) • [إدارة المزايا وبوابات الإطلاق](#ar-rollout) • [البنية التقنية](#ar-architecture) • [التشغيل والإعداد](#ar-setup) • [الفحوصات وبوابة الإصدار](#ar-checks) • [المحتوى الشرعي والمصادر](#ar-sources)

---

<a id="ar-whats-new"></a>

#### ما الجديد في الإصدار 1.0.5+6

- **أداة الشاشة الرئيسية بمشغّل حيّ:** تعرض الأداة الآن حالة تشغيل التلاوة الجارية وأزرار التحكم فيها مباشرة (`WidgetPlaybackBinder`)، إلى جانب الصلاة القادمة والتاريخ الهجري والمراجعات المستحقة والورد اليومي.
- **تقييم داخل التطبيق:** طلب تقييم Google Play بمراعاة الحصص (`app_review`) دون إزعاج متكرر للمستخدم.
- **دراسة الآية:** تفسير القرآن الكريم الميسّر وترجمة معاني القرآن بالإنجليزية داخل القارئ نفسه (`quran_study`).
- **مشاركة الخير (`share_good`):** روابط دعوة وأثر قابل للتتبع داخل الشيفرة، لكنها ما تزال خلف بوابة إيقاف افتراضية ريثما يُنشر الخادم — انظر [إدارة المزايا وبوابات الإطلاق](#ar-rollout).

<a id="ar-features"></a>

### المزايا الأساسية

#### 1. قراءة القرآن، دراسة الآيات، والتلاوة الصوتية
- **المصحف الشريف:** عرض صفحات المصحف عبر حزمة [`qcf_quran_plus`](https://pub.dev/packages/qcf_quran_plus) بالاستناد إلى نص تنزيل برواية حفص عن عاصم وبالرسم العثماني (`assets/data/quran.json`)، مع فصل البسملة وقت العرض دون المساس بالنص المرجعي.
- **أدوات القارئ:** البحث في السور والآيات، العلامات المرجعية، ملاحظات الآيات المحفوظة محليًا (`Isar`)، آية اليوم، التنقل السريع (صفحة / سورة / جزء)، وضع التركيز، تلوين التجويد، طبقة تلوين قوة الحفظ على الصفحة، وإبقاء الشاشة مضاءة أثناء القراءة.
- **دراسة الآية (`quran_study`):** نافذة مخصّصة لكل آية (عبر الضغط المطوّل أو محدد الآيات في القارئ) تعرض:
  - **التفسير الميسر** (مجمع الملك فهد لطباعة المصحف الشريف — الإصدار `3.0`).
  - **ترجمة معاني القرآن بالإنجليزية** (مركز رواد للترجمة — الإصدار `1.0.20` عبر QuranEnc) مع الحواشي وإسناد المصدر وإمكانية نسخ المرجع.
- **التلاوة الصوتية والتنزيل دون اتصال:** تشغيل متواصل في الخلفية عبر `just_audio` و`audio_service` لـ **16 قارئًا**، مع تكرار نطاق آيات محدد، وتنزيل السور أو الأجزاء محليًا خارج ذاكرة التخزين المؤقت القابلة للمسح (`AudioDownloadsPage`) مع التحقق من الشبكة (Wi-Fi / شبكات محدودة البيانات).
- **نقطة استئناف القراءة (`reading_checkpoint`):** حفظ آخر موضع قراءة محليًا مع بنية جاهزة لحل تعارض المزامنة السحابية عند تفعيلها.

#### 2. الحفظ الذكي والمراجعة ومسار البالغين
- **محرك الجلسات الموحّد (`V2SessionEngine`):** دورة حفظ منظّمة تمر بمراحل التعلم، الحفظ، التسميع، المعالجة عند الخطأ، ومراجعة المقاطع، مع مسار البالغين (من الفاتحة أو من جزء عمّ) وخطط يومية ومخصّصة.
- **التكرار المتباعد والاحتفاظ:** جدولة المراجعة بخوارزمية FSRS، توصيات **المدرب الذكي**، **توقّع النسيان**، و**مراجعة الصلاة (`prayer_review`)** لربط جلسات المراجعة القصيرة بأوقات الصلوات بتأكيد صريح من المستخدم.
- **فحص التلاوة والمراجعة الصوتية:** تحويل الكلام إلى نص على الجهاز (`speech_to_text`) ومقارنته بنص الآية على مستوى الكلمة بثلاثة مستويات دقة (70%، 85%، 92%)، مع **المراجعة بلا يدين** بالصوت دون لمس الشاشة، و**المراجعة بالاستماع**، و**التدريب على السورة**.
- **متدرّب المتشابهات (`similar_ayah_index.json`):** تدريب عملي على **30 زوجًا معتمدًا** من الآيات المتشابهة مع كشف مواضع الالتباس أثناء التسميع.
- **تخصيص رحلة البالغين (`adult_journey`):** تكييف التجربة حسب الهدف والوقت المتاح يوميًا (5 / 10 / 20 دقيقة) مع بطاقة عودة لطيفة عند الانقطاع لمدة 7 أيام فأكثر.

#### 3. رحلة الأطفال ومتابعة الأسرة
- **عالم الأطفال التفاعلي:** خريطة جزر ومنازل متدرجة مع شخصية «تالية»، عملات ونجوم وكنوز وعلامات للأجزاء، ومراحل حفظ ومراجعة مصغّرة، وألعاب تعليمية قصيرة، ووضع الاستماع قبل النوم (`KidsBedtimeListenPage`).
- **ربط ولي الأمر ولوحة العائلة:** ربط عبر رمز QR أو رمز نصي صالح لـ 15 دقيقة، مع رمز PIN اختياري محمي محليًا، و**لوحة العائلة** لمتابعة تقدّم الطفل والتقرير الشهري وملخّص التدريب الأسبوعي والممارسة العائلية المشتركة ووعود المكافآت ورسائل التشجيع المعتمدة (`kids_encouragement`) وتلميحات الخطة عن بُعد (عند تفعيل المزامنة السحابية).

#### 4. الختمة الشخصية والجماعية
- **الختمة الشخصية:** إعداد الخطة وتوزيع الورد اليومي، لوحة متابعة، بوابة تأكيد القراءة، شاشة إتمام الختمة وإهدائها مع شهادة ختمة قابلة للمشاركة، سجل الختمات، و**دعاء ختم القرآن** من النص المعتمد (`assets/data/khatm_dua.json`).
- **الختمة الجماعية:** مشاركة ختمة مع الآخرين وحجز الأجزاء ومتابعة الإنجاز المشترك عبر دوال Supabase عند تهيئة المزامنة.

#### 5. مواقيت الصلاة، الأذان، الأذكار، والمواسم الهجرية
- **مواقيت الصلاة والأذان:** حساب محلي دقيق عبر `adhan` ودليل مدن مضمّن (`assets/data/prayer_cities.json`)، مع خدمة أندرويد أصلية (`packages/talia_prayer_delivery`) لجدولة الأذان عبر `AlarmManager` واستعادة المنبّهات بعد إعادة التشغيل أو تغيير الوقت، وتشغيل مقاطع الأذان المضمّنة في خدمة وسائط مخصّصة.
- **رفيق الصلاة (اختياري ومغلق افتراضيًا):** تذكيرات قبل الصلاة وبعدها مع تسجيل التأكيد بفعل صريح من المستخدم فقط.
- **الأذكار (`azkar_release.json`):** أذكار الصباح والمساء، الأذكار العامة، الأدعية المأثورة، **أذكار بعد الصلاة** في أوقاتها، المفضلة، البحث، الاستماع الصوتي، المسبحة الحرة، **الورد الذكي** القابل للاستئناف مع نقاط XP وبطاقة مشاركة، ووضع **القراءة الليلية الهادئة (`QuietNight`)** دون عدّاد. تقتصر الواجهة على السجلات المعتمدة في `assets/data/azkar_release.json` (116 سجلًا).
- **رفيق المواسم الهجرية (`seasons`):** متابعة مواسم شعبان، رمضان والعشر الأواخر (مع عدّاد الإفطار وسجل التراويح)، عيد الفطر وصيام ست من شوال، عشر ذي الحجة وعيد الأضحى، رأس السنة الهجرية، عاشوراء، يوم الجمعة وسورة الكهف، الأيام البيض، وصيام الاثنين والخميس — مع إمكانية تعطيل كل موسم على حدة.

#### 6. التقدم، سهولة الوصول، وأداة الشاشة الرئيسية
- **التحفيز والشهادات:** السلاسل اليومية، نقاط XP والمستويات، خريطة النشاط السنوية، الأوسمة، **ملخص العام الهجري (`hijriYearRecap`)**، وشهادات إنجاز قابلة للحفظ والمشاركة بصيغة PDF أو صورة.
- **المظهر وسهولة الوصول:** الوضع الفاتح والداكن والأسود الكامل (OLED)، و**وضع الوضوح (`ClarityMode`)** الذي يكبّر نصوص الواجهة (`≥ 1.3×`) مع الإبقاء على مقاس خطوط المصحف ثابتًا عبر `SystemTextScale`.
- **أداة الشاشة الرئيسية لأندرويد (`TaliaHomeWidgetProvider`):** تعرض الصلاة القادمة، التاريخ الهجري، المراجعات المستحقة، الورد اليومي، وحالة **تشغيل التلاوة المباشرة وأزرار التحكم** عبر `WidgetPlaybackBinder`، مع معاينة حيّة للأحجام وتخصيص الأقسام من الإعدادات.
- **حماية البيانات والنسخ الاحتياطي والشفافية:**
  - تصدير نسخة احتياطية محلية مضغوطة ومفحوصة بـ SHA/Checksum (`BackupPage`)، واستعادة في وضع الصيانة (`RestoreMaintenanceApp`) محمية بوحدة القبول الأصلية `packages/talia_data_admission`.
  - **مركز الثقة (`كيف نحفظ المحتوى وخصوصيتك`)**، سياسة الخصوصية، صفحة المصادر والتراخيص، دليل الاستخدام الداخلي، وإفصاح استخدام الميكروفون للتلاوة الصوتية.
  - عزل بيانات الحسابات محليًا على الجهاز، دعم الحذف الكامل للحساب سحابيًا ومحليًا، وتكامل تحديثات Google Play (`in_app_update`) والتقييم داخل التطبيق (`in_app_review`).

</div>

---

<a id="ar-rollout"></a>

<div dir="rtl">

### إدارة المزايا وبوابات الإطلاق

- يمكن للمستخدم تشغيل أو إيقاف المزايا الاختيارية المتاحة لحسابه من **الإعدادات ← مزايا التطبيق** (`FeaturesSettingsPage`) مثل: التكرار في القارئ، ملاحظات الآيات، تنزيل التلاوات، توقّع النسيان، مراجعة الصلاة، المراجعة بلا يدين، أذكار بعد الصلاة، الختمة الجماعية، وأداة الشاشة الرئيسية.
- بعض المزايا مدمجة في الشيفرة لكنها مضبوطة على الإيقاف الافتراضي في [`lib/core/experience/rollout_manifest.dart`](lib/core/experience/rollout_manifest.dart) ريثما تكتمل متطلبات التشغيل أو الاعتماد:
  - `shareGood` (مشاركة الخير عبر الروابط العميقة وإحصاء الأثر — يتطلب تهيئة `SHARE_GOOD_LINK_HOST` والخادم).
  - `readingCheckpointCloud` (المزامنة السحابية لنقاط استئناف القراءة؛ الحفظ المحلي يعمل تلقائيًا).
  - `portableAccountImport` و`recoverableBackupRestore` (الاستيراد الانتقائي للحساب المسجّل والاستبدال الكامل القابل للاسترداد).
  - `dailyReviewTask` (ضمن باقة البالغين) و`tabletSpread` (عرض صفحتين للأجهزة اللوحية)، وبعض عناصر إثراء الأطفال المؤجلة (`learningLessons`، `spokenGuidance`، `weeklyPack`، `recitationPortfolio`).

</div>

---

<a id="ar-architecture"></a>

<div dir="rtl">

### البنية التقنية وهيكلة المشروع

يتبع التطبيق **Clean Architecture** بهيكلة **Feature-First** مع **Cubit-Only** عبر `flutter_bloc`، وإرجاع النتائج عبر `Either` من `dartz`، وحقن اعتمادات يدوي عبر `get_it` في [`lib/core/di/injection.dart`](lib/core/di/injection.dart) ووحدات الحقن الفرعية (`lib/core/di/*_injection.dart`).

</div>

<div dir="ltr">

```mermaid
graph TD
    UI[Presentation<br/>Pages, Widgets & Cubits] --> Domain[Domain<br/>UseCases, Entities & Policies]
    Domain --> RepoInterface[Repository Interfaces]
    RepoImpl[Data<br/>Repository Implementations] -. implements .-> RepoInterface
    RepoImpl --> Local[Local Storage<br/>Isar 3.4.1, SharedPreferences & SecureStorage]
    RepoImpl --> Native[Android Native Plugins<br/>talia_prayer_delivery & talia_data_admission]
    RepoImpl --> Remote[Optional Remote<br/>Supabase & Audio CDNs]

    style UI fill:#1A6B5A,stroke:#fff,stroke-width:2px,color:#fff
    style Domain fill:#D4A843,stroke:#fff,stroke-width:2px,color:#000
    style RepoInterface fill:#D4A843,stroke:#fff,stroke-width:2px,color:#000
    style RepoImpl fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Local fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Native fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Remote fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
```

```text
talia_quran/
├── lib/
│   ├── core/                         # DI, GoRouter, theme, l10n, Isar, sync, backup, home_widget, memorization V2
│   └── features/
│       ├── adult_journey/            # Adult personalization, time budgets, gentle return
│       ├── app_review/               # Quota-aware in-app review prompts
│       ├── app_update/               # Google Play in-app updates
│       ├── auth/                     # Optional Supabase authentication & account recovery
│       ├── azkar/                    # Approved azkar, smart wird, quiet night, tasbeeh
│       ├── certificate/              # PDF & image completion certificates
│       ├── group_khatmah/            # Shared multi-user khatmah
│       ├── hifz/                     # Base memorization records & recitation practice
│       ├── home/                     # Home dashboard, daily checklist, heatmap, prayer sheet
│       ├── khatmah/                  # Personal khatmah plans, history & khatm dua
│       ├── kids_encouragement/       # Parent-to-child fixed encouragements & stickers
│       ├── memorization_plus/        # Plans, V2 sessions, kids journey, guardian linking, similar ayahs
│       ├── onboarding/               # First-run onboarding & experience setup
│       ├── prayer_companion/         # Opt-in prayer check-ins & reminders
│       ├── prayer_review/            # Prayer-window short memorization reviews
│       ├── progress/                 # Stats, achievements, forgetting forecast, Hijri recap
│       ├── quran/                    # Mushaf reader, search, bookmarks, notes, audio & offline downloads
│       ├── quran_study/              # Bundled Tafsir Al-Muyassar & Rowwad English translation
│       ├── seasons/                  # Hijri seasonal companion & fasting/ramadan trackers
│       ├── settings/                 # Feature toggles, backup, trust center, sources, debug labs
│       ├── share_good/               # Gated invite links, Good Impact & install-referrer ingress
│       ├── splash/, streak/, xp/     # App startup, consistency streaks & XP engine
│       └── tutorial_guide/           # Searchable in-app user guide
├── packages/
│   ├── talia_prayer_delivery/        # Android AlarmManager & foreground AdhanPlaybackService
│   ├── talia_data_admission/         # Android native file/DB admission broker for safe backup/restore
│   └── flutter_secure_storage/       # Workspace-vendored encrypted storage plugin (11.2.0)
├── assets/data/                      # Canonical Quran corpus, manifest, azkar allowlist & study bundle
├── supabase/                         # Lexical SQL migrations (37 files) & PostgreSQL contract tests
├── scripts/                          # Release verification, Supabase contract & asset validation scripts
├── tools/                            # Icon font generator (TaliaIcons) & study-bundle validators
└── test/                             # 788 unit, widget, and integration test files
```

</div>

<div dir="rtl">

#### الحزم والتقنيات الرئيسية

| المجال | الحزم والأنظمة المستخدمة |
|---|---|
| إطار العمل | Flutter `>=3.44.0`، Dart `^3.12.0` (`pubspec.yaml`) |
| الحالة وحقن الاعتمادات | `flutter_bloc` (`^9.1.1`)، `get_it` (`^9.2.1`)، `dartz` (`^0.10.1`) |
| التوجيه والروابط العميقة | `go_router` (`^18.0.2`)، `app_links` (`^7.2.2`) |
| التخزين المحلي والأمان | `isar_community` (`3.4.1`)، `shared_preferences`، `flutter_secure_storage` (محلي)، `talia_data_admission` |
| المزامنة والخلفية (اختياري) | `supabase_flutter` (`^2.8.0`)، `workmanager` (`^0.10.9`) |
| المصحف والصوت والنطق | `qcf_quran_plus` (`0.0.8`)، `just_audio`، `audio_service`، `audio_session`، `speech_to_text` |
| الصلاة والمواسم والإشعارات | `adhan`، `talia_prayer_delivery`، `hijri`، `flutter_local_notifications` |
| الأداة المنزلية، الشهادات، المتجر | `home_widget`، `qr_flutter`، `mobile_scanner`، `pdf`، `printing`، `in_app_update`، `in_app_review` |

</div>

---

<a id="ar-setup"></a>

<div dir="rtl">

### التشغيل والإعداد

**المتطلبات:** Flutter `>=3.44.0` وDart SDK `^3.12.0` كما هو محدد في [`pubspec.yaml`](pubspec.yaml).

</div>

<div dir="ltr">

```bash
git clone https://github.com/sayedsaad96/talia_quran.git
cd talia_quran
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

</div>

<div dir="rtl">

تشغيل `flutter run` دون متغيّرات يشغّل التطبيق **بوضع محلي كامل** دون أي اتصال بـ Supabase. لتفعيل المزامنة السحابية يجب تمرير `SUPABASE_URL` (يبدأ بـ `https://`) و`SUPABASE_ANON_KEY` معًا:

</div>

<div dir="ltr">

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

</div>

<div dir="rtl">

**ملاحظات مهمة للمطوّرين:**
- **حقن الاعتمادات:** يدوي بالكامل في [`lib/core/di/injection.dart`](lib/core/di/injection.dart)؛ أمر `build_runner` لا يولّد `get_it`.
- **توليد الشيفرة (`build.yaml`):** يولّد مخططات `Isar` (`*.g.dart`) وقوالب اختبارات `mockito` فقط؛ أي نموذج Isar جديد أو اختبار `@GenerateMocks` يجب تسجيله في [`build.yaml`](build.yaml).
- **الترجمة (`l10n.yaml`):** ملف القالب هو [`lib/core/l10n/app_ar.arb`](lib/core/l10n/app_ar.arb). عند إضافة نص جديد أضفه إلى `app_ar.arb` و[`lib/core/l10n/app_en.arb`](lib/core/l10n/app_en.arb) ثم نفّذ `flutter gen-l10n`.
- **قاعدة البيانات السحابية:** مصدر الحقيقة هو [`supabase/migrations/`](supabase/migrations/) وتُطبَّق بالترتيب المعجمي. راجع [`supabase/README.md`](supabase/README.md).
- **روابط الاستعادة ومشاركة الخير:** يمكن تمرير `SUPABASE_PASSWORD_RECOVERY_REDIRECT_TO` (الافتراضي `taliaquran://auth/update-password`) و`SHARE_GOOD_LINK_HOST` عند تفعيل المزايا المرتبطة.

</div>

---

<a id="ar-checks"></a>

<div dir="rtl">

### الفحوصات وبوابة الإصدار

</div>

<div dir="ltr">

```bash
flutter analyze
flutter test
flutter test test/path/to/file_test.dart
```

</div>

<div dir="rtl">

على نظام **Windows**، بوابة التحقق الرسمية قبل الإصدار هي [`scripts/verify_v1_release.ps1`](scripts/verify_v1_release.ps1):

</div>

<div dir="ltr">

```powershell
# Verification only (lockfile, l10n, build_runner drift, flutter analyze, full test suite, Supabase contracts)
./scripts/verify_v1_release.ps1

# Build signed/configured Android App Bundle (requires TALIA_RELEASE_DART_DEFINES_FILE or -OfflineBuild)
./scripts/verify_v1_release.ps1 -BuildAndroidRelease
```

</div>

<div dir="rtl">

يتحقق السكربت من ثبات `pubspec.lock`، وعدم انحراف الملفات المولّدة، ونجاح التحليل والاختبارات، ووجود الأصول المعتمدة، وحفظ مقاطع الأذان الستة في الأندرويد، ومحاذاة المكتبات الأصلية 64-بت لصفحات `16 KB`، إلى جانب سكربتات فحص Supabase في [`scripts/verify_supabase_migrations.ps1`](scripts/verify_supabase_migrations.ps1) و[`scripts/verify_supabase_contract.ps1`](scripts/verify_supabase_contract.ps1).

</div>

---

<a id="ar-sources"></a>

<div dir="rtl">

### سلامة المحتوى الشرعي والمصادر

ملف [`assets/data/quran.json`](assets/data/quran.json) هو نص تنزيل المعتمد حرفيًا، ولا يُعدّل لأغراض العرض أو البحث؛ وتُفصل البسملة وقت التشغيل فقط عبر `lib/core/quran/quran_basmalah.dart`.

> Tanzil Quran Text Copyright (C) 2007-2021 Tanzil Project  
> License: Creative Commons Attribution 3.0  
> https://tanzil.net

جميع الأصول الشرعية مسجّلة ببصمات `SHA-256` وبيانات الاعتماد في [`assets/data/content_manifest.json`](assets/data/content_manifest.json) و[`assets/data/quran_study/study_manifest.json`](assets/data/quran_study/study_manifest.json) (التفسير الميسر v3.0 من مجمع الملك فهد، وترجمة المعاني الإنجليزية من مركز رواد v1.0.20 عبر QuranEnc، وأذكار `assets/data/azkar_release.json`، ودعاء الختم `assets/data/khatm_dua.json`). يظهر الإشعار والروابط داخل التطبيق تحت **الإعدادات ← المصادر والتراخيص**. راجع السياسة الكاملة في [`docs/TALIA_ISLAMIC_CONTENT_SOURCES_POLICY.md`](docs/TALIA_ISLAMIC_CONTENT_SOURCES_POLICY.md).

</div>

---

<a id="english"></a>

## English

**Talia (تالية)** is an **offline-first** Flutter companion for reading the Mushaf, studying ayahs, memorizing with spaced repetition and on-device speech checks, following a personal or group khatmah, keeping prayer times and azkar, and guiding kids with family monitoring. Cloud sync via Supabase is strictly optional; without it, all user data stays local on the device.

> Navigation uses five adaptive destinations (bottom navigation bar on phones, `NavigationRail` on screens `>= 600` dp wide): **Home**, **Quran**, **Memorization**, **Azkar**, and **Progress**, paired with a persistent `QuranMiniPlayerBar`.

**Quick links:** [Screenshots](#screenshots) • [What's New in 1.0.5+6](#en-whats-new) • [Core Features](#en-features) • [Feature Controls & Rollout](#en-rollout) • [Technical Architecture](#technical-architecture) • [Getting Started](#en-setup) • [Checks & Release Gate](#en-checks) • [Islamic Content & Attribution](#quran-text)

---

<a id="en-whats-new"></a>

#### What's new in 1.0.5+6

- **Live home-screen widget playback:** the Android widget now shows the current recitation state with playback controls (`WidgetPlaybackBinder`), alongside the next prayer, Hijri date, due reviews, and daily wird.
- **In-app review:** quota-aware Google Play review prompts (`app_review`) without repeatedly nagging the user.
- **Ayah study:** *Al-Tafsir Al-Muyassar* and the English meaning translation, available directly inside the reader (`quran_study`).
- **Share Good (`share_good`):** invite links and impact tracking are integrated in code, but remain behind a default-off rollout gate until the backend is deployed — see [Feature controls and rollout gates](#en-rollout).

<a id="en-features"></a>

### Core features

#### 1. Reading, Ayah Study, and Audio Recitation
- **Mushaf Reader:** Page rendering via [`qcf_quran_plus`](https://pub.dev/packages/qcf_quran_plus) (`0.0.8`) backed by the verbatim Tanzil Quran text (`assets/data/quran.json`, Hafs 'an Asim, Uthmani script). Display separates the basmalah at runtime without altering stored records.
- **Reader Tools:** Surah and ayah search, bookmarks, local per-ayah notes (`Isar`), daily ayah, quick page/surah/juz jump, focus mode, Tajweed colors, memorization-strength page overlay, and keep-screen-awake while reading.
- **Ayah Study (`quran_study`):** Long-press or open the accessible ayah picker (`AyahStudySheet`) to view:
  - **Al-Tafsir Al-Muyassar** (King Fahd Glorious Quran Printing Complex, edition `3.0`, Arabic).
  - **English Meaning Translation** (Rowwad Translation Center, version `1.0.20` via QuranEnc), including footnotes and copyable source citations.
- **Continuous Playback & Offline Audio:** Background recitation across **16 reciters** via `just_audio` and `audio_service`, ayah-range repeat, and durable surah/juz downloads (`AudioDownloadsPage`) stored outside purgeable OS cache with metered-network/Wi-Fi safeguards.
- **Reading Checkpoints (`reading_checkpoint`):** Local last-read checkpoint persistence with conflict-aware remote sync interfaces.

#### 2. Adult Memorization, Smart Review, and Personalization
- **V2 Session Engine (`V2SessionEngine`):** Phased memorization workflow (`learning`, `memorizing`, `reciting`, `remediation`, and block review), supporting adult forward/backward paths as well as daily and custom plans.
- **Spaced Repetition & Retention:** FSRS scheduling, Smart Coach recommendations, a forgetting forecast, and **Prayer-Linked Review (`prayer_review`)** for short post-prayer review assignments with explicit user confirmation.
- **Speech Check & Hands-Free Modes:** On-device `speech_to_text` evaluation with word-level diffing across three accuracy levels (70%, 85%, 92%), **Hands-Free Review**, **Listening Review**, and **Practice by Surah**.
- **Similar-Ayah Trainer (`similar_ayah_index.json`):** Curated practice across **30 owner-approved pairs** with confusion detection during recitation.
- **Adult Journey Personalization (`adult_journey`):** Goal-based home suggestions, 5/10/20-minute daily time budgets, and a gentle-return card after 7+ days away.

#### 3. Kids Quran Journey & Family Companion
- **Kids Island Journey:** Interactive map with the Talia character, coins, stars, treasures, juz markers, stage lessons, short learning games (`KidsLearningGamePage`), and bedtime listening (`KidsBedtimeListenPage`).
- **Guardian Linking & Family Dashboard:** 15-minute QR or manual pairing codes (`qr_flutter`, `mobile_scanner`), optional local guardian PIN (`flutter_secure_storage`), Family Dashboard, child detail view, monthly reports, weekly coaching, shared family practice, parent promises/rewards, remote plan hints, and fixed-template encouragements (`kids_encouragement`). Cloud-backed sync activates only when Supabase is configured.

#### 4. Personal & Group Khatmah
- **Personal Khatmah:** Setup and daily wird pacing, dashboard, read-confirmation gate, completion and dedication flow, shareable certificate, history, and the approved **Khatm Dua** (`assets/data/khatm_dua.json`).
- **Group Khatmah:** Collaborative juz claiming and shared progress tracking backed by Supabase RPCs.

#### 5. Prayer Times, Azkar, and Hijri Seasons
- **Prayer Times & Adhan:** Local prayer calculation (`adhan`) with bundled city coordinates (`assets/data/prayer_cities.json`) and native Android `AlarmManager` + foreground `AdhanPlaybackService` delivery via `packages/talia_prayer_delivery` (including reboot/timezone alarm recovery and bundled Adhan clips).
- **Opt-In Prayer Companion:** Disabled by default; provides preparation, check-in, and follow-up prompts where prayer confirmation is always an explicit user action.
- **Azkar (`azkar_release.json`):** Morning, Evening, General Azkar, Quranic/Sunnah Duas, time-windowed **After-Prayer Azkar**, favorites, search, audio playback, Free Tasbeeh, resumable **Smart Wird** (with XP & share cards), and counter-free **Quiet Night** reading. Only the 116 approved records in `assets/data/azkar_release.json` are displayed.
- **Seasons Companion (`seasons`):** Hijri-aware seasonal guidance for Sha'ban, Ramadan & the Last Ten Nights (Iftar countdown & Tarawih log), Eid al-Fitr & Shawwal 6 fasting, Dhul-Hijjah ten days & Eid al-Adha, Hijri New Year, Ashura, Friday / Al-Kahf, White Days, and Monday–Thursday fasting — each individually toggleable.

#### 6. Progress, Accessibility, Backup, and Home Widget
- **Progress & Certificates:** Streaks, XP & levels, year-long activity heatmap, achievement badges, **Hijri Year Recap**, and shareable/printable PDF and image certificates.
- **Theming & Clarity Mode:** Light, Dark, and Pure Black (OLED) themes, plus **Clarity Mode** (`>= 1.3x` UI text scaling while preserving exact Mushaf glyph proportions via `SystemTextScale`).
- **Android Home-Screen Widget (`TaliaHomeWidgetProvider`):** Displays next prayer, Hijri date, due reviews, daily wird, and **live Quran playback state & controls** via `WidgetPlaybackBinder`, with an in-app size-aware preview and per-section toggles.
- **Data Protection, Backup & Store Integration:**
  - Local gzipped backup export with checksum verification (`BackupPage`), maintenance-mode cold restore (`RestoreMaintenanceApp`) protected by `packages/talia_data_admission`, and per-domain protection status (`DataProtectionPanel`).
  - **Trust Center** (*How we protect content and your privacy*), Privacy Policy, Sources & Licenses, searchable in-app User Guide, voice disclosure dialog, full local+cloud account deletion, Google Play In-App Updates (`in_app_update`), and quota-aware In-App Review (`in_app_review`).

---

<a id="en-rollout"></a>

### Feature controls and rollout gates

- Shipped optional features can be toggled per owner under **Settings → App features** (`FeaturesSettingsPage`).
- Additional modules exist in the codebase behind default-off release gates in [`lib/core/experience/rollout_manifest.dart`](lib/core/experience/rollout_manifest.dart):
  - `shareGood` (invite links, Good Impact, and install-referrer attribution — requires backend deployment and `SHARE_GOOD_LINK_HOST`)
  - `readingCheckpointCloud` (remote checkpoint sync; local checkpoints operate locally)
  - `portableAccountImport` & `recoverableBackupRestore` (signed-in portable import & full replacement restore gates)
  - `dailyReviewTask` (`AdultJourneyFeature`) and `tabletSpread` (`ExperienceFeature`)
  - Deferred kids enrichment items (`learningLessons`, `spokenGuidance`, `weeklyPack`, `recitationPortfolio`)

---

<h2 id="technical-architecture">Technical architecture</h2>

Talia follows **Clean Architecture** with a **feature-first** layout (`lib/features/<feature>/{data,domain,presentation}`), `flutter_bloc` **Cubits**, `dartz` `Either` error handling, and manual `get_it` registration in [`lib/core/di/injection.dart`](lib/core/di/injection.dart) and modular `lib/core/di/*_injection.dart` files.

```mermaid
graph TD
    UI[Presentation<br/>Pages, Widgets & Cubits] --> Domain[Domain<br/>UseCases, Entities & Policies]
    Domain --> RepoInterface[Repository Interfaces]
    RepoImpl[Data<br/>Repository Implementations] -. implements .-> RepoInterface
    RepoImpl --> Local[Local Storage<br/>Isar 3.4.1, SharedPreferences & SecureStorage]
    RepoImpl --> Native[Android Native Plugins<br/>talia_prayer_delivery & talia_data_admission]
    RepoImpl --> Remote[Optional Remote<br/>Supabase & Audio CDNs]

    style UI fill:#1A6B5A,stroke:#fff,stroke-width:2px,color:#fff
    style Domain fill:#D4A843,stroke:#fff,stroke-width:2px,color:#000
    style RepoInterface fill:#D4A843,stroke:#fff,stroke-width:2px,color:#000
    style RepoImpl fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Local fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Native fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
    style Remote fill:#0D1117,stroke:#fff,stroke-width:2px,color:#fff
```

```text
talia_quran/
├── lib/
│   ├── core/                         # DI, GoRouter, theme, l10n, Isar, sync, backup, home_widget, memorization V2
│   └── features/
│       ├── adult_journey/            # Adult personalization, time budgets, gentle return
│       ├── app_review/               # Quota-aware in-app review prompts
│       ├── app_update/               # Google Play in-app updates
│       ├── auth/                     # Optional Supabase authentication & account recovery
│       ├── azkar/                    # Approved azkar, smart wird, quiet night, tasbeeh
│       ├── certificate/              # PDF & image completion certificates
│       ├── group_khatmah/            # Shared multi-user khatmah
│       ├── hifz/                     # Base memorization records & recitation practice
│       ├── home/                     # Home dashboard, daily checklist, heatmap, prayer sheet
│       ├── khatmah/                  # Personal khatmah plans, history & khatm dua
│       ├── kids_encouragement/       # Parent-to-child fixed encouragements & stickers
│       ├── memorization_plus/        # Plans, V2 sessions, kids journey, guardian linking, similar ayahs
│       ├── onboarding/               # First-run onboarding & experience setup
│       ├── prayer_companion/         # Opt-in prayer check-ins & reminders
│       ├── prayer_review/            # Prayer-window short memorization reviews
│       ├── progress/                 # Stats, achievements, forgetting forecast, Hijri recap
│       ├── quran/                    # Mushaf reader, search, bookmarks, notes, audio & offline downloads
│       ├── quran_study/              # Bundled Tafsir Al-Muyassar & Rowwad English translation
│       ├── seasons/                  # Hijri seasonal companion & fasting/ramadan trackers
│       ├── settings/                 # Feature toggles, backup, trust center, sources, debug labs
│       ├── share_good/               # Gated invite links, Good Impact & install-referrer ingress
│       ├── splash/, streak/, xp/     # App startup, consistency streaks & XP engine
│       └── tutorial_guide/           # Searchable in-app user guide
├── packages/
│   ├── talia_prayer_delivery/        # Android AlarmManager & foreground AdhanPlaybackService
│   ├── talia_data_admission/         # Android native file/DB admission broker for safe backup/restore
│   └── flutter_secure_storage/       # Workspace-vendored encrypted storage plugin (11.2.0)
├── assets/data/                      # Canonical Quran corpus, manifest, azkar allowlist & study bundle
├── supabase/                         # Lexical SQL migrations (37 files) & PostgreSQL contract tests
├── scripts/                          # Release verification, Supabase contract & asset validation scripts
├── tools/                            # Icon font generator (TaliaIcons) & study-bundle validators
└── test/                             # 788 unit, widget, and integration test files
```

### Tech stack

| Area | Packages |
|---|---|
| App | Flutter `>=3.44.0`, Dart `^3.12.0` (`pubspec.yaml`) |
| State & DI | `flutter_bloc` (`^9.1.1`), `get_it` (`^9.2.1`), `dartz` (`^0.10.1`) |
| Routing & Links | `go_router` (`^18.0.2`), `app_links` (`^7.2.2`) |
| Local Data & Security | `isar_community` (`3.4.1`), `shared_preferences`, `flutter_secure_storage` (local), `talia_data_admission` |
| Sync & Background | `supabase_flutter` (`^2.8.0`, optional), `workmanager` (`^0.10.9`) |
| Quran, Audio & Speech | `qcf_quran_plus` (`0.0.8`), `just_audio`, `audio_service`, `audio_session`, `speech_to_text` |
| Prayer, Time & Alerts | `adhan`, `talia_prayer_delivery`, `hijri`, `flutter_local_notifications` |
| Widget, Certificates & Play | `home_widget`, `qr_flutter`, `mobile_scanner`, `pdf`, `printing`, `in_app_update`, `in_app_review` |

---

<a id="en-setup"></a>

### Getting started

Requirements: Flutter `>=3.44.0` and Dart `^3.12.0` per [`pubspec.yaml`](pubspec.yaml).

```bash
git clone https://github.com/sayedsaad96/talia_quran.git
cd talia_quran
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Running without `--dart-define` starts the app local-only. Cloud sync activates only when both defines are passed and `SUPABASE_URL` starts with `https://`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<anon-key>
```

**Developer notes:**
- **Dependency injection:** Manual `get_it` registration in [`lib/core/di/injection.dart`](lib/core/di/injection.dart); `build_runner` does not generate the service locator.
- **Code generation ([`build.yaml`](build.yaml)):** Generates Isar schemas (`*.g.dart`) and mockito mocks only. Register every new Isar model or `@GenerateMocks` test in `build.yaml`.
- **Localization ([`l10n.yaml`](l10n.yaml)):** [`lib/core/l10n/app_ar.arb`](lib/core/l10n/app_ar.arb) is the template. Add new keys to both `app_ar.arb` and [`lib/core/l10n/app_en.arb`](lib/core/l10n/app_en.arb), then run `flutter gen-l10n`.
- **Supabase schema:** [`supabase/migrations/`](supabase/migrations/) is the source of truth, applied in lexical order. See [`supabase/README.md`](supabase/README.md).
- **Optional defines:** `SUPABASE_PASSWORD_RECOVERY_REDIRECT_TO` (defaults to `taliaquran://auth/update-password`) and `SHARE_GOOD_LINK_HOST` (paired with Android Gradle `ORG_GRADLE_PROJECT_shareGoodLinkHost`).
- **Memorization engine rules:** Documented in [`docs/memorization_v2_product_rules.md`](docs/memorization_v2_product_rules.md).

---

<a id="en-checks"></a>

### Checks and release gate

```bash
flutter analyze
flutter test
flutter test test/path/to/file_test.dart
```

On Windows, the release verification gate is [`scripts/verify_v1_release.ps1`](scripts/verify_v1_release.ps1):

```powershell
# Verification only (lockfile, l10n, build_runner drift, flutter analyze, full test suite, Supabase contracts)
./scripts/verify_v1_release.ps1

# Build Android App Bundle (requires TALIA_RELEASE_DART_DEFINES_FILE or -OfflineBuild)
./scripts/verify_v1_release.ps1 -BuildAndroidRelease
```

The script enforces `pubspec.lock`, regenerates l10n and `build_runner` outputs and checks for drift, runs `flutter analyze` and the full test suite, verifies Supabase migration/contract checks when DB environment variables are present, and (with `-BuildAndroidRelease`) validates `SHARE_GOOD_LINK_HOST`, approved asset allowlists, raw Adhan clips, and 16 KB ELF page alignment on 64-bit Android native libraries.

---

<h2 id="quran-text">Quran text and Islamic content</h2>

`assets/data/quran.json` contains the verbatim Tanzil Quran text. It is never rewritten for UI or search layout; basmalah separation happens strictly at runtime (`lib/core/quran/quran_basmalah.dart`).

> Tanzil Quran Text Copyright (C) 2007-2021 Tanzil Project  
> License: Creative Commons Attribution 3.0  
> https://tanzil.net

All bundled religious datasets are tracked with `SHA-256` digests and provenance metadata in [`assets/data/content_manifest.json`](assets/data/content_manifest.json) and [`assets/data/quran_study/study_manifest.json`](assets/data/quran_study/study_manifest.json) (including *Al-Tafsir Al-Muyassar* v3.0, Rowwad Translation Center v1.0.20, `assets/data/azkar_release.json`, and `assets/data/khatm_dua.json`). The attribution notices are also accessible inside the app under **Settings → Sources & licenses**. Content governance rules live in [`docs/TALIA_ISLAMIC_CONTENT_SOURCES_POLICY.md`](docs/TALIA_ISLAMIC_CONTENT_SOURCES_POLICY.md).
