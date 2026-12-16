# سباق الحروف العربية — Arabic Letters Racing

لعبة سباق سيارات تعليمية ثلاثية الأبعاد لتعليم الأطفال الحروف العربية والمدود الثلاثة (الألف، الواو، الياء) والمقاطع والكلمات.
مبنية بمحرك **Godot 4.4.1** (GDScript) وتُصدَّر إلى **Android (APK/AAB)** و**iOS (Xcode)**.

An educational 3D racing game that teaches Arabic letters and the three long vowels (*madd*). Built with **Godot 4.4.1**; targets **Android** and **iOS**.

---

## تحميل التطبيق / Download

أحدث نسخة قابلة للتثبيت تُبنى تلقائياً على GitHub Actions:

**https://github.com/hamza2234/Carsport/releases/download/apk-latest/ArabicLettersRacing.apk**

طريقة التثبيت على أندرويد:
1. حمّل ملف `ArabicLettersRacing.apk` من الرابط أعلاه.
2. افتح الملف من مجلد التنزيلات.
3. اسمح بالتثبيت من هذا المصدر إذا طلب النظام ذلك.
4. شغّل اللعبة «سباق الحروف».

---

## طريقة اللعب

- السيارة تسير تلقائياً على طريق بثلاثة مسارات.
- يسمع اللاعب سؤالاً صوتياً بالعربية (مثال: «بَا»).
- تظهر ثلاثة حواجز ثلاثية الأبعاد تحمل ثلاثة مقاطع (بُو – بَا – بِي).
- **اسحب يميناً أو يساراً** على الشاشة لتغيير المسار واختيار الإجابة.
- الإجابة الصحيحة: نقاط + نجوم + صوت «أحسنت يا …» باسم اللاعب.
- الإجابة الخاطئة: تصادم حقيقي، تظهر الإجابة الصحيحة مع شرح تعليمي.
- ثلاث قلوب لكل مرحلة؛ فقدانها ينهي المحاولة.

## المراحل

| # | المرحلة | المحتوى |
|---|---------|---------|
| 1 | المد بالألف | بَا، تَا، ثَا، جَا، حَا، خَا، دَا، رَا، سَا، مَا |
| 2 | المد بالواو | بُو، تُو، ثُو، جُو، حُو، خُو، دُو، رُو، سُو، مُو |
| 3 | المد بالياء | بِي، تِي، ثِي، جِي، حِي، خِي، دِي، رِي، سِي، مِي |
| 4 | التمييز بين المدود | خلط المدود الثلاثة |
| 5 | الكلمات والمقاطع | كلمات من الحروف نفسها |
| 6+ | مراحل متقدمة | سرعة أعلى وبيئات مختلفة (مدينة، صحراء، غابة، طريق سريع، مدينة ليلاً) |

---

## بنية المشروع

```
godot/ArabicLettersRacing/     مشروع Godot الكامل
  project.godot
  export_presets.cfg           إعداد تصدير Android
  scenes/main.tscn             المشهد الرئيسي
  scripts/
    autoload/                  GameState, SaveGame, Sound, Content
    gameplay/                  car_controller, race_manager, question_row, gate, camera_rig
    world/                     world_builder, car_builder, mesh_kit, mats
    ui/                        ui_root, hud, screens, overlays, ui_theme
  assets/                      الخطوط، الأصوات، النصوص، الأيقونات
  tests/dev_harness.tscn       أداة اختبار تلتقط لقطات شاشة لكل الحالات
tools/                         مولدات الأصول (نصوص، أصوات، بيانات المحتوى)
assets_shared/                 المخزن الأصلي للأصول المولدة + قاعدة بيانات الأسئلة
```

### فصل الأنظمة

- **القيادة**: `car_controller.gd` (CharacterBody3D + `move_and_slide`, تصادم حقيقي مع الحواجز).
- **الأسئلة**: `race_manager.gd` + `question_row.gd` + `gate.gd` (لا تعرف شيئاً عن فيزياء السيارة).
- **العالم**: `world_builder.gd` يبني الطريق والبيئة على شكل مقاطع (chunks) وتُعاد تدويرها للأداء.
- **المحتوى**: `assets/data/content.json` — أضف حروفاً أو كلمات جديدة دون تعديل الكود.
- **الحفظ**: `user://save.json` (الاسم، النقاط، النجوم، السيارات المفتوحة، الصوت).

## تشغيل المشروع

```bash
# Godot 4.4.1
godot --path godot/ArabicLettersRacing
```

## إعادة توليد الأصول

```bash
python3 tools/gen_content.py     # قاعدة بيانات الأسئلة
python3 tools/gen_audio.py       # نطق عربي (TTS) + مؤثرات + موسيقى
python3 tools/gen_textures.py    # الأرضيات، الواجهات، الأيقونات
```

## التصدير إلى Android

```bash
cd godot/ArabicLettersRacing
godot --headless --export-debug   "Android" build/android/ArabicLettersRacing.apk
godot --headless --export-release "Android" build/android/ArabicLettersRacing.apk
```

لبناء **AAB** لمتجر Google Play: افتح `Project > Export > Android` وفعّل `Use Gradle Build` ثم اختر صيغة `Android App Bundle`.

### نسخة موقعة للنشر

الملف المنشور على GitHub مبني بـ debug signing لتتمكن من تثبيته فوراً. للنشر في المتاجر أنشئ مفتاحك الخاص:

```bash
keytool -genkeypair -v -keystore release.keystore -alias arabicletters \
  -keyalg RSA -keysize 2048 -validity 10000
```

ثم ضع مسار المفتاح وكلمة المرور في `Project > Export > Android > Keystore` وصدّر:
`godot --headless --export-release "Android" build/android/ArabicLettersRacing.aab` (بعد تفعيل Gradle Build).

لبناء **iOS**: صدّر مشروع Xcode من Godot ثم ابنِ IPA على macOS:

```bash
godot --headless --export-release "iOS" build/ios/ArabicLettersRacing.ipa
```

> يتطلب التصدير إلى iOS جهاز macOS مع Xcode وفريق توقيع Apple.

## الاختبار الآلي

```bash
xvfb-run -a godot --path godot/ArabicLettersRacing --rendering-driver opengl3 \
  --audio-driver Dummy res://tests/dev_harness.tscn
```

يلتقط الحزمة 13 لقطة في `shots/` تغطي القائمة، المراحل، السيارات، الإعدادات، العد التنازلي، السباق، الإجابة الصحيحة، الخطأ، الاستئناف، وشاشة النتيجة.

## ملاحظات

- كل الأصوات والرسومات مولّدة برمجياً داخل المستودع (لا أصول خارجية محمية بحقوق).
- الحفظ محلي بالكامل، لا يحتاج التطبيق إلى إنترنت ولا إلى أي أذونات حساسة (فقط `VIBRATE` للاهتزاز عند الإجابة).
- الأداء: مقاطع عالم مُعاد استخدامها، MultiMesh للأشجار والأعمدة، ظلال محدودة المدى، وتقليل الجودة تلقائياً على الأجهزة الضعيفة.
