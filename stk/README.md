# وضع التعلّم العربي على SuperTuxKart

هذا المجلد يضيف منهج القراءة (الصف الأول الابتدائي 2027) إلى لعبة
[SuperTuxKart](https://github.com/supertuxkart/stk-code) نفسها — لا نسخة مقلّدة.

## ما الذي يُضاف

| المسار | الوظيفة |
|---|---|
| `src/learning/curriculum_data.{hpp,cpp}` | 118 مستوى و1900 سؤال مولّدة من `assets_shared/data/curriculum.json` |
| `src/learning/learning_progress.{hpp,cpp}` | حفظ نجوم كل مستوى (0–3) في `learning_progress.txt` |
| `src/states_screens/learning_screen.{hpp,cpp}` | شاشة التعلّم: «ماذا تتعلم» + السؤال + ثلاثة خيارات + تكرار عند الخطأ |
| `data/gui/screens/learning.stkgui` | واجهة الشاشة |
| `data/learning/audio/*.ogg` | 677 مقطعاً صوتياً عربياً (الحروف، المدود، الكلمات، التشجيع) |
| `apply_to_stk.sh` | ينسخ كل ما سبق إلى نسخة stk-code ويضيف زر «التعلّم» في القائمة الرئيسية |

## المنهج

- الوحدات الست من الكتاب: أسرتي، مدرستي، وطني، صحتي وبيئتي، هواياتي وألعابي، العالم من حولي.
- لكل حرف **أربعة مستويات**: شكل الحرف، المد القصير (بَ بُ بِ)، المد الطويل (بَا بُو بِي)، كلمات الحرف.
- بعد كل وحدة مستوى مراجعة، والمستوى التالي لا يُفتح إلا بعد نجاح السابق.
- الخطأ يعيد السؤال نفسه (تكرار حتى الحفظ)، والنجاح يحتاج 90% لثلاث نجوم.

## البناء

```bash
git clone --depth 1 https://github.com/supertuxkart/stk-code.git stk-src
./stk/apply_to_stk.sh stk-src
cmake -S stk-src -B stk-build -DCMAKE_BUILD_TYPE=Release
cmake --build stk-build -j"$(nproc)"
```

أو عبر GitHub Actions: `.github/workflows/stk-build.yml` يبني اللعبة كاملة مع وضع التعلّم.
