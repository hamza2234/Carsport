#!/usr/bin/env python3
"""Builds the shared Arabic content database used by both the Unity and Godot builds."""
import json, os, unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets_shared", "data", "content.json")

FATHA, DAMMA, KASRA = "\u064e", "\u064f", "\u0650"
ALIF, WAW, YA = "\u0627", "\u0648", "\u064a"

LETTERS = ["ا", "ب", "ت", "ث", "ج", "ح", "خ", "د", "ذ", "ر", "ز", "س", "ش",
           "ص", "ض", "ط", "ظ", "ع", "غ", "ف", "ق", "ك", "ل", "م", "ن", "ه", "و", "ي"]
LETTER_NAMES = {
    "ا": "ألف", "ب": "باء", "ت": "تاء", "ث": "ثاء", "ج": "جيم", "ح": "حاء",
    "خ": "خاء", "د": "دال", "ذ": "ذال", "ر": "راء", "ز": "زاي", "س": "سين",
    "ش": "شين", "ص": "صاد", "ض": "ضاد", "ط": "طاء", "ظ": "ظاء", "ع": "عين",
    "غ": "غين", "ف": "فاء", "ق": "قاف", "ك": "كاف", "ل": "لام", "م": "ميم",
    "ن": "نون", "ه": "هاء", "و": "واو", "ي": "ياء",
}

# letters taught in the first three levels (short, easy to hear)
EARLY_LETTERS = ["ب", "ت", "ث", "ج", "ح", "خ", "د", "ر", "س", "م", "ن", "ل"]
TATWEEL = "\u0640"

MADDS = [
    {"id": "alif", "name": "المد بالألف", "mark": ALIF, "vowel": FATHA,
     "vowel_name": "الفتحة", "color": "#4FC3F7",
     "hint": "المد بالألف: فتحة ثم ألف ( ـَا )"},
    {"id": "waw", "name": "المد بالواو", "mark": WAW, "vowel": DAMMA,
     "vowel_name": "الضمة", "color": "#FFB74D",
     "hint": "المد بالواو: ضمة ثم واو ( ـُو )"},
    {"id": "ya", "name": "المد بالياء", "mark": YA, "vowel": KASRA,
     "vowel_name": "الكسرة", "color": "#BA68C8",
     "hint": "المد بالياء: كسرة ثم ياء ( ـِي )"},
]

MADD_LETTER = {"alif": ALIF, "waw": WAW, "ya": YA}
MADD_VOWEL = {"alif": FATHA, "waw": DAMMA, "ya": KASRA}

WORDS = [
    ("bab", "بَاب", "الباب", "alif"),
    ("tut", "تُوت", "التوت", "waw"),
    ("fil", "فِيل", "الفيل", "ya"),
    ("nur", "نُور", "النور", "waw"),
    ("maa", "مَاء", "الماء", "alif"),
    ("yad", "يَد", "اليد", "alif"),
    ("bayt", "بَيْت", "البيت", "ya"),
    ("qalam", "قَلَم", "القلم", "alif"),
    ("shams", "شَمْس", "الشمس", "alif"),
    ("qamar", "قَمَر", "القمر", "alif"),
    ("walad", "وَلَد", "الولد", "alif"),
    ("samak", "سَمَك", "السمك", "alif"),
    ("hut", "حُوت", "الحوت", "waw"),
    ("dik", "دِيك", "الديك", "ya"),
    ("rich", "رِيش", "الريش", "ya"),
    ("ful", "فُول", "الفول", "waw"),
    ("tin", "تِين", "التين", "ya"),
    ("zayt", "زَيْت", "الزيت", "ya"),
    ("kitab", "كِتَاب", "الكتاب", "alif"),
    ("usfur", "عُصْفُور", "العصفور", "waw"),
    ("jamal", "جَمَل", "الجمل", "alif"),
    ("khubz", "خُبْز", "الخبز", "waw"),
    ("suq", "سُوق", "السوق", "waw"),
    ("dubb", "دُبّ", "الدب", "waw"),
    ("rumman", "رُمَّان", "الرمان", "waw"),
    ("mawz", "مَوْز", "الموز", "alif"),
    ("batta", "بَطَّة", "البطة", "alif"),
    ("halib", "حَلِيب", "الحليب", "ya"),
    ("arnab", "أَرْنَب", "الأرنب", "alif"),
    ("shajar", "شَجَر", "الشجر", "alif"),
]

NAMES = [
    ("محمد", "boy"),
    ("أحمد", "boy"),
    ("علي", "boy"),
    ("عمر", "boy"),
    ("يوسف", "boy"),
    ("خالد", "boy"),
    ("سلمان", "boy"),
    ("عبدالله", "boy"),
    ("فيصل", "boy"),
    ("نواف", "boy"),
    ("راشد", "boy"),
    ("سعيد", "boy"),
    ("طارق", "boy"),
    ("كريم", "boy"),
    ("آدم", "boy"),
    ("زيد", "boy"),
    ("حمزة", "boy"),
    ("مصطفى", "boy"),
    ("إبراهيم", "boy"),
    ("ماجد", "boy"),
    ("عبدالرحمن", "boy"),
    ("عبدالعزيز", "boy"),
    ("بدر", "boy"),
    ("تركي", "boy"),
    ("فهد", "boy"),
    ("مازن", "boy"),
    ("معاذ", "boy"),
    ("أنس", "boy"),
    ("بلال", "boy"),
    ("جمال", "boy"),
    ("حسن", "boy"),
    ("حسين", "boy"),
    ("حمد", "boy"),
    ("حاتم", "boy"),
    ("رائد", "boy"),
    ("سامي", "boy"),
    ("سيف", "boy"),
    ("شادي", "boy"),
    ("صالح", "boy"),
    ("صلاح", "boy"),
    ("طلال", "boy"),
    ("عادل", "boy"),
    ("عبدالكريم", "boy"),
    ("عصام", "boy"),
    ("عثمان", "boy"),
    ("فارس", "boy"),
    ("قاسم", "boy"),
    ("مالك", "boy"),
    ("محسن", "boy"),
    ("مشعل", "boy"),
    ("منصور", "boy"),
    ("موسى", "boy"),
    ("نادر", "boy"),
    ("نبيل", "boy"),
    ("ناصر", "boy"),
    ("هشام", "boy"),
    ("وليد", "boy"),
    ("ياسر", "boy"),
    ("يحيى", "boy"),
    ("أمين", "boy"),
    ("أيمن", "boy"),
    ("باسل", "boy"),
    ("جابر", "boy"),
    ("زياد", "boy"),
    ("سامر", "boy"),
    ("سهيل", "boy"),
    ("شريف", "boy"),
    ("صابر", "boy"),
    ("عمار", "boy"),
    ("غسان", "boy"),
    ("فادي", "boy"),
    ("كمال", "boy"),
    ("لؤي", "boy"),
    ("مروان", "boy"),
    ("نزار", "boy"),
    ("وسام", "boy"),
    ("سارة", "girl"),
    ("فاطمة", "girl"),
    ("مريم", "girl"),
    ("نورة", "girl"),
    ("ليلى", "girl"),
    ("هند", "girl"),
    ("ريم", "girl"),
    ("جنى", "girl"),
    ("لمى", "girl"),
    ("دانة", "girl"),
    ("شهد", "girl"),
    ("أمل", "girl"),
    ("هدى", "girl"),
    ("سلمى", "girl"),
    ("رنا", "girl"),
    ("ياسمين", "girl"),
    ("ملك", "girl"),
    ("رقية", "girl"),
    ("أسيل", "girl"),
    ("جود", "girl"),
    ("لين", "girl"),
    ("تالا", "girl"),
    ("إيمان", "girl"),
    ("عائشة", "girl"),
    ("خديجة", "girl"),
    ("بتول", "girl"),
    ("ميار", "girl"),
    ("رغد", "girl"),
    ("هيا", "girl"),
    ("نايا", "girl"),
    ("أروى", "girl"),
    ("إسراء", "girl"),
    ("أميرة", "girl"),
    ("أنوار", "girl"),
    ("آلاء", "girl"),
    ("بشرى", "girl"),
    ("تسنيم", "girl"),
    ("جميلة", "girl"),
    ("حنان", "girl"),
    ("خلود", "girl"),
    ("دعاء", "girl"),
    ("دلال", "girl"),
    ("رحاب", "girl"),
    ("رفيف", "girl"),
    ("روان", "girl"),
    ("زينب", "girl"),
    ("سمر", "girl"),
    ("سناء", "girl"),
    ("شذى", "girl"),
    ("صفية", "girl"),
    ("عبير", "girl"),
    ("علياء", "girl"),
    ("غادة", "girl"),
    ("فرح", "girl"),
    ("لطيفة", "girl"),
    ("مروة", "girl"),
    ("منى", "girl"),
    ("مها", "girl"),
    ("نجود", "girl"),
    ("نسرين", "girl"),
    ("نهى", "girl"),
    ("هبة", "girl"),
    ("وفاء", "girl"),
    ("وداد", "girl"),
    ("يسرى", "girl"),
    ("أفنان", "girl"),
    ("جمانة", "girl"),
    ("حصة", "girl"),
    ("عالية", "girl"),
    ("غالية", "girl"),
    ("لولوة", "girl"),
    ("مشاعل", "girl"),
    ("منال", "girl"),
    ("نادية", "girl"),
    ("نوف", "girl"),
    ("هيفاء", "girl"),
]

UI_AUDIO = [
    ("ui_welcome", "أهلاً بك في سباق الحروف العربية"),
    ("ui_enter_name", "اكتب اسمك ثم اضغط ابدأ"),
    ("ui_prompt_alif", "اختر المقطع الذي فيه مد بالألف"),
    ("ui_prompt_waw", "اختر المقطع الذي فيه مد بالواو"),
    ("ui_prompt_ya", "اختر المقطع الذي فيه مد بالياء"),
    ("ui_prompt_mixed", "اختر المقطع الصحيح"),
    ("ui_prompt_words", "اختر الكلمة الصحيحة"),
    ("ui_correct", "أحسنت"),
    ("ui_correct_hero", "أحسنت يا بطل"),
    ("ui_excellent", "ممتاز"),
    ("ui_amazing", "رائع جداً"),
    ("ui_wrong", "الإجابة الصحيحة هي"),
    ("ui_try_again", "حاول مرة أخرى"),
    ("ui_go", "انطلق"),
    ("ui_level_done", "أنهيت المرحلة"),
    ("ui_three_stars", "ممتاز، حصلت على ثلاث نجوم"),
    ("ui_new_car", "مبروك، فتحت سيارة جديدة"),
    ("ui_final_answer", "الإجابة الصحيحة"),
    ("ui_listen", "استمع للسؤال"),
    ("ui_game_over", "انتهت المحاولات"),
]

MODES = [
    {"id": "listen", "title": "اسمع واختر", "subtitle": "يسمع المقطع ويختار الحاجز الصحيح", "icon": "speaker"},
    {"id": "madd", "title": "تحدي المدود", "subtitle": "يميز بين بَا وبُو وبِي", "icon": "target"},
    {"id": "words", "title": "الكلمة والصورة", "subtitle": "يسمع كلمة ويختار الكلمة الصحيحة", "icon": "star"},
    {"id": "hunt", "title": "صيد الحروف", "subtitle": "يسمع اسم الحرف ويجمع الحرف", "icon": "trophy"},
    {"id": "complete", "title": "أكمل الكلمة", "subtitle": "يختار المقطع الناقص في الكلمة", "icon": "badge"},
    {"id": "train", "title": "قطار الحروف", "subtitle": "يختار أول مقطع في الكلمة", "icon": "train"},
    {"id": "memory", "title": "ذاكرة الحروف", "subtitle": "يسمع الصوت ويختار من الذاكرة", "icon": "memory"},
]

WORLDS = [
    {"id": "city", "title": "المدينة", "environment": "city", "music": "city", "sky": "#4F86D6"},
    {"id": "forest", "title": "الغابة", "environment": "forest", "music": "forest", "sky": "#3F8A5C"},
    {"id": "desert", "title": "الصحراء", "environment": "desert", "music": "desert", "sky": "#E0B978"},
    {"id": "island", "title": "الجزيرة", "environment": "island", "music": "island", "sky": "#39A6C8"},
    {"id": "mountains", "title": "جبال ثلجية", "environment": "mountains", "music": "snow", "sky": "#9FB8D8"},
]

# The game follows the first-grade reading book (قراءتي الجديدة 2026) unit by
# unit: every unit gets one letter level and one word level built from the
# letters that unit teaches.
BOOK_UNITS = [
    {"title": "الوحدة الأولى: أسرتي", "letters": ["ب", "م", "د", "ف"],
     "environment": "city", "music": "city"},
    {"title": "الوحدة الثانية: مدرستي", "letters": ["ر", "س", "ن", "ت"],
     "environment": "forest", "music": "forest"},
    {"title": "الوحدة الثالثة: وطني", "letters": ["و", "ي", "ق", "ل", "ط", "ع"],
     "environment": "desert", "music": "desert"},
    {"title": "الوحدة الرابعة: صحتي وبيئتي", "letters": ["ح", "ش", "ز", "ج", "ص"],
     "environment": "island", "music": "island"},
    {"title": "الوحدة الخامسة: هواياتي وألعابي", "letters": ["ا", "ض", "خ", "ث", "ك"],
     "environment": "mountains", "music": "snow"},
    {"title": "الوحدة السادسة: العالم من حولي", "letters": ["غ", "ه", "ذ", "ظ"],
     "environment": "city_night", "music": "city"},
]

LEVELS = []
for _i, _unit in enumerate(BOOK_UNITS):
    _letters = _unit["letters"]
    LEVELS.append({
        "id": 2 * _i + 1,
        "title": _unit["title"],
        "subtitle": "حروف الوحدة: " + " ".join(_letters),
        "madd": "mixed", "mode": "madd", "letters": _letters,
        "environment": _unit["environment"], "music": _unit["music"],
        "questions": 12, "base_speed": 9.0 + _i * 1.6,
        "speed_step": 0.35 + _i * 0.05, "difficulty": 1 + _i // 2,
        "crawl": 0.42 + _i * 0.03, "hide_cards": _i == 0,
    })
    LEVELS.append({
        "id": 2 * _i + 2,
        "title": _unit["title"] + " — كلمات",
        "subtitle": "كلمات من دروس الوحدة",
        "madd": "words", "mode": "words", "letters": _letters,
        "environment": _unit["environment"], "music": _unit["music"],
        "questions": 12, "base_speed": 10.0 + _i * 1.6,
        "speed_step": 0.40 + _i * 0.05, "difficulty": 2 + _i // 2,
        "crawl": 0.44 + _i * 0.03,
    })

LEVELS += [
    {"id": 13, "title": "صيد الحروف", "subtitle": "اسمع الحرف واختره", "madd": "letters", "mode": "hunt",
     "environment": "mountains", "music": "snow", "questions": 14, "base_speed": 17.0, "speed_step": 0.60,
     "difficulty": 3, "crawl": 0.52},
    {"id": 14, "title": "أكمل الكلمة", "subtitle": "المقطع الناقص", "madd": "complete", "mode": "complete",
     "environment": "island", "music": "island", "questions": 16, "base_speed": 18.5, "speed_step": 0.65,
     "difficulty": 4, "crawl": 0.54},
    {"id": 15, "title": "قطار الحروف", "subtitle": "أول مقطع في الكلمة", "madd": "words", "mode": "train",
     "environment": "forest", "music": "forest", "questions": 16, "base_speed": 19.5, "speed_step": 0.70,
     "difficulty": 4, "crawl": 0.54},
    {"id": 16, "title": "ذاكرة الحروف", "subtitle": "تذكّر الصوت واختر", "madd": "mixed", "mode": "memory",
     "environment": "city_night", "music": "city", "questions": 16, "base_speed": 21.0, "speed_step": 0.80,
     "difficulty": 5, "crawl": 0.58},
    {"id": 17, "title": "بطل الحروف", "subtitle": "المرحلة الأخيرة", "madd": "words", "mode": "words",
     "environment": "city_night", "music": "city", "questions": 20, "base_speed": 24.0, "speed_step": 1.00,
     "difficulty": 5, "crawl": 0.64},
]


CARS = [
    {"id": "falcon", "name": "الصقر", "color": "#E53935", "accent": "#FFD54F", "unlock_level": 0},
    {"id": "sahara", "name": "الصحراء", "color": "#FB8C00", "accent": "#FFFFFF", "unlock_level": 3},
    {"id": "ocean", "name": "المحيط", "color": "#1E88E5", "accent": "#00E5FF", "unlock_level": 5},
    {"id": "forest", "name": "الغابة", "color": "#2E7D32", "accent": "#C6FF00", "unlock_level": 7},
    {"id": "royal", "name": "الملكي", "color": "#6A1B9A", "accent": "#FFD700", "unlock_level": 10},
    {"id": "snow", "name": "الجليد", "color": "#E3F2FD", "accent": "#0288D1", "unlock_level": 12},
]


def letter_forms(ch: str) -> dict:
    return {
        "isolated": ch,
        "initial": ch + TATWEEL,
        "medial": TATWEEL + ch + TATWEEL,
        "final": TATWEEL + ch,
    }


def build():
    syllables = []
    for m in MADDS:
        for letter in LETTERS:
            if letter == MADD_LETTER[m["id"]]:
                continue
            text = letter + MADD_VOWEL[m["id"]] + MADD_LETTER[m["id"]]
            syllables.append({
                "id": f"{m['id']}_{letter}",
                "text": text,
                "letter": letter,
                "letter_name": LETTER_NAMES[letter],
                "madd": m["id"],
                "audio": f"syl_{m['id']}_{ord(letter)}",
            })

    # Each word records its leading madd syllable so "أكمل الكلمة" can blank it out.
    syll_texts = sorted({sy["text"] for sy in syllables}, key=len, reverse=True)

    def split_lead(word):
        for st in syll_texts:
            if word.startswith(st) and len(word) > len(st):
                return st, word[len(st):]
        return "", word

    words = []
    for w in WORDS:
        lead, rest = split_lead(w[1])
        words.append({"id": w[0], "text": w[1], "hint": w[2], "madd": w[3],
                      "audio": f"word_{w[0]}", "lead": lead, "rest": rest})

    data = {
        "meta": {"version": 2, "title": "سباق الحروف العربية", "author": "Arabic Letters Racing"},
        "letters": [{"char": l, "name": LETTER_NAMES[l],
                     "audio": f"letter_{ord(l)}",
                     "forms": letter_forms(l)} for l in LETTERS],
        "madds": MADDS,
        "syllables": syllables,
        "words": words,
        "levels": LEVELS,
        "modes": MODES,
        "worlds": WORLDS,
        "cars": CARS,
        "names": [{"name": n, "gender": g} for n, g in NAMES],
        "ui_audio": [{"id": i, "text": t} for i, t in UI_AUDIO] + [
            {"id": "praise_hero_m", "text": "أحسنت يا بطل"},
            {"id": "praise_hero_f", "text": "أحسنت يا بطلة"},
            {"id": "ui_listen_hint", "text": "استمع جيداً ثم اختر"},
            {"id": "ui_letters", "text": "تعلّم الحروف"},
            {"id": "ui_or", "text": "أو"},
            {"id": "cast_welcome", "text": "أهلاً بك يا بطل! هل أنت مستعد؟"},
            {"id": "cast_ready", "text": "استعد!"},
            {"id": "cast_find_alif", "text": "ابحث عن المد بالألف!"},
            {"id": "cast_find_waw", "text": "ابحث عن المد بالواو!"},
            {"id": "cast_find_ya", "text": "ابحث عن المد بالياء!"},
            {"id": "cast_find_mixed", "text": "انتبه، المدود مختلطة!"},
            {"id": "cast_find_words", "text": "اسمع الكلمة واختر الصحيح!"},
            {"id": "cast_wrong_retry", "text": "لا بأس! سوف نسأل نفس السؤال مرة أخرى، استمع جيداً"},
            {"id": "cast_voice_guide", "text": "اتبع الصوت واذهب إلى الطريق الصحيح"},
            {"id": "cast_find_letters", "text": "اسمع الحرف واختره!"},
            {"id": "cast_find_train", "text": "رتّب مقاطع الكلمة!"},
            {"id": "cast_find_memory", "text": "تذكّر الصوت جيداً واختر!"},
            {"id": "cast_stars5", "text": "ممتاز! لقد جمعت خمس نجوم!"},
            {"id": "cast_try_again", "text": "حاول مرة أخرى، أنت تستطيع التعلم!"},
            {"id": "cast_reward", "text": "طريق المكافآت! اجمع النجوم"},
            {"id": "cast_perfect", "text": "أنت بطل الحروف!"},
            {"id": "cast_companion", "text": "أنا صديقك في السباق، هيا بنا!"},
            {"id": "cast_level_start", "text": "هيا بنا نتعلم ونلعب!"},
        ],
        "ui_texts": {
            "app_title": "سباق الحروف العربية",
            "start": "ابدأ اللعب",
            "levels": "المراحل",
            "settings": "الإعدادات",
            "name_placeholder": "اكتب اسمك",
            "play": "العب",
            "pause": "إيقاف مؤقت",
            "resume": "متابعة",
            "restart": "إعادة",
            "menu": "القائمة",
            "score": "النقاط",
            "stars": "النجوم",
            "question": "السؤال",
            "listen": "استمع",
            "correct": "إجابة صحيحة",
            "wrong": "إجابة خاطئة",
            "music": "الموسيقى",
            "sfx": "المؤثرات",
            "voice": "الصوت",
            "language": "العربية",
            "next": "التالي",
            "retry": "حاول مرة أخرى",
            "level_locked": "أكمل المرحلة السابقة",
            "level_done": "أحسنت! أنهيت المرحلة",
            "you_got": "حصلت على",
            "of": "من",
            "garage": "السيارات",
            "car_locked": "أكمل مراحل أكثر لفتح هذه السيارة",
            "select": "اختيار",
            "selected": "مُختارة",
            "best": "الأفضل",
            "back": "رجوع",
            "sensitivity": "حساسية السحب",
            "learn": "تعلّم الحروف",
            "boy": "ولد",
            "girl": "بنت",
            "photo": "أضف صورتك",
            "change_photo": "غيّر الصورة",
            "restart_level": "أعد المرحلة",
            "mistake": "أخطأت! أعد المرحلة من البداية",
            "who_are_you": "من أنت؟",
            "forms": "أشكال الحرف",
            "letters_title": "الحروف والمدود",
            "tap_letter": "اضغط على الحرف لتسمع صوته",
        },
    }

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"wrote {OUT}: {len(syllables)} syllables, {len(words)} words, {len(LEVELS)} levels")


if __name__ == "__main__":
    build()
