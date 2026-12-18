#!/usr/bin/env python3
"""Builds the shared Arabic content database used by both the Unity and Godot builds."""
import json, os, sys, unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets_shared", "data", "content.json")

sys_path_added = os.path.dirname(os.path.abspath(__file__))
if sys_path_added not in sys.path:
    sys.path.insert(0, sys_path_added)
from curriculum import (UNITS as BOOK_LETTER_UNITS, WORDS as BOOK_WORDS,  # noqa: E402
                        WORDS_START as BOOK_START, WORDS_END as BOOK_END)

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

LETTER_NAMES.update({"ة": "تاء مربوطة", "أ": "ألف"})

# Every letter the book teaches, including the ones without their own madd form.
BOOK_LETTERS = [l for _unit_name, _unit_letters in BOOK_LETTER_UNITS for l in _unit_letters]
SYLLABLE_LETTERS = [l for l in BOOK_LETTERS if l != "ة"]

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

STAGE_MADDS = [
    {"id": "short", "name": "الحركات القصيرة", "mark": FATHA, "vowel": "",
     "vowel_name": "الحركات", "color": "#81C784",
     "hint": "الحركة القصيرة: فتحة أو ضمة أو كسرة ( ـَ ـُ ـِ )"},
    {"id": "long", "name": "المدود الطويلة", "mark": ALIF, "vowel": "",
     "vowel_name": "المدود", "color": "#4DD0E1",
     "hint": "المد الطويل: بَا بُو بِي ( ـَا ـُو ـِي )"},
]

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
    {"id": "word_start", "title": "كلمات تبدأ بالحرف", "subtitle": "يختار الكلمة التي تبدأ بالحرف", "icon": "star"},
    {"id": "word_end", "title": "كلمات تنتهي بالحرف", "subtitle": "يختار الكلمة التي تنتهي بالحرف", "icon": "star"},
]

WORLDS = [
    {"id": "city", "title": "المدينة", "environment": "city", "music": "city", "sky": "#4F86D6"},
    {"id": "forest", "title": "الغابة", "environment": "forest", "music": "forest", "sky": "#3F8A5C"},
    {"id": "desert", "title": "الصحراء", "environment": "desert", "music": "desert", "sky": "#E0B978"},
    {"id": "island", "title": "الجزيرة", "environment": "island", "music": "island", "sky": "#39A6C8"},
    {"id": "mountains", "title": "جبال ثلجية", "environment": "mountains", "music": "snow", "sky": "#9FB8D8"},
    {"id": "olivermath", "title": "وادي الزيتون", "environment": "olivermath", "music": "forest", "sky": "#6E9E7C"},
    {"id": "dunas", "title": "كثبان الصحراء", "environment": "dunas", "music": "desert", "sky": "#E4B978"},
    {"id": "paradiso", "title": "جزيرة الفردوس", "environment": "paradiso", "music": "island", "sky": "#39A6C8"},
]

# The game follows the first-grade reading book (قراءتي الجديدة 2026) unit by
# unit: every unit gets one letter level and one word level built from the
# letters that unit teaches.
BOOK_UNITS = [
    {"title": "الوحدة الأولى: أسرتي", "letters": ["ب", "م", "د", "ف"],
     "environment": "city", "music": "city"},
    {"title": "الوحدة الثانية: مدرستي", "letters": ["ر", "س", "ن", "ت", "ة"],
     "environment": "olivermath", "music": "forest"},
    {"title": "الوحدة الثالثة: وطني", "letters": ["و", "ي", "ق", "ل", "ع"],
     "environment": "dunas", "music": "desert"},
    {"title": "الوحدة الرابعة: صحتي وبيئتي", "letters": ["ح", "ش", "ز", "ج", "ص"],
     "environment": "paradiso", "music": "island"},
    {"title": "الوحدة الخامسة: هواياتي وألعابي", "letters": ["أ", "ض", "خ", "ث", "ك"],
     "environment": "mountains", "music": "snow"},
    {"title": "الوحدة السادسة: العالم من حولي", "letters": ["غ", "ه", "ذ", "ظ"],
     "environment": "city_night", "music": "city"},
]

# Every letter of the book is taught in four graded stages, exactly like the
# lesson order in "كتاب القراءة - الأول الابتدائي": shape, short vowels, the
# three long madds, then words. Level ids stay sequential so the save file and
# the level screen can keep unlocking them in order.
STAGES = [
    ("letter", "hunt", "letters", "حَرْف {name}",
     "أَتَعَرَّفُ عَلَى شَكْلِ حَرْفِ {name} وَأُمَيِّزُهُ بَيْنَ الْحُرُوف", 6),
    ("short", "madd", "short", "مَدُّ {name}: {shorts}",
     "أَنْطِقُ {name} مَعَ الْحَرَكَاتِ الْقَصِيرَة: فَتْحَة وَضَمَّة وَكَسْرَة", 6),
    ("long", "madd", "long", "مُدُودُ {name}: {longs}",
     "أَقْرَأُ الْمَدَّ الطَّوِيلَ لِحَرْفِ {name} وَأُمَيِّزُ بَيْنَ الْمَدُود", 8),
    ("words", "words", "words", "كَلِمَاتُ {name}",
     "أَقْرَأُ كَلِمَاتٍ فِيهَا حَرْفُ {name}", 8),
]


def _stage_texts(letter):
    short = " ".join(letter + mark for mark in (FATHA, DAMMA, KASRA))
    if letter == "أ":
        short = "أَ أُ إِ"
    longs = []
    for m in MADDS:
        if letter == MADD_LETTER[m["id"]]:
            continue
        longs.append(letter + MADD_VOWEL[m["id"]] + MADD_LETTER[m["id"]])
    if letter == "أ":
        longs = ["آ"]
    return short, " ".join(longs)


LEVELS = []
_lid = 0


def _add(level):
    """Appends a level with the pacing values that grow along the whole course."""
    global _lid
    _lid += 1
    lv = dict(level)
    lv["id"] = _lid
    lv["base_speed"] = round(8.5 + _lid * 0.09, 2)
    lv["speed_step"] = round(0.25 + _lid * 0.004, 3)
    lv["difficulty"] = min(5, 1 + _lid // 26)
    lv["crawl"] = round(0.42 + _lid * 0.0014, 3)
    lv["hide_cards"] = _lid <= 3
    LEVELS.append(lv)


# One letter at a time: shape, short vowels, madd, then the book words that
# start or end with it, and only then the next letter.
for _ui, _unit in enumerate(BOOK_UNITS):
    for _letter in _unit["letters"]:
        _name = LETTER_NAMES[_letter]
        _short, _long = _stage_texts(_letter)
        _common = {
            "unit": _ui + 1, "unit_title": _unit["title"],
            "letter": _letter, "letter_name": _name,
            "environment": _unit["environment"], "music": _unit["music"],
        }
        _add(dict(_common, stage="letter", mode="hunt", madd="letters", letters=[_letter],
                  title="حَرْف %s" % _name,
                  subtitle="أَتَعَرَّفُ عَلَى شَكْلِ حَرْفِ %s وَأُمَيِّزُهُ بَيْنَ الْحُرُوف" % _name,
                  questions=6))
        if _letter != "ة":
            if _short:
                _add(dict(_common, stage="short", mode="madd", madd="short", letters=[_letter],
                          title="حَرَكَاتُ %s: %s" % (_name, _short),
                          subtitle="أَنْطِقُ %s مَعَ الْحَرَكَاتِ الْقَصِيرَة: فَتْحَة وَضَمَّة وَكَسْرَة" % _name,
                          questions=6))
            if _long:
                _add(dict(_common, stage="long", mode="madd", madd="long", letters=[_letter],
                          title="مُدُودُ %s: %s" % (_name, _long),
                          subtitle="أَقْرَأُ الْمَدَّ الطَّوِيلَ لِحَرْفِ %s وَأُمَيِّزُ بَيْنَ الْمَدُود" % _name,
                          questions=8))

        # Book words for this letter, once its sounds are done.
        _starts = BOOK_START.get(_letter, [])
        _ends = BOOK_END.get(_letter, [])
        _words_common = dict(_common, letters=[_letter], madd="words", mode="words", stage="words")
        if len(_starts) >= 3:
            _add(dict(_words_common, mode="word_start", stage="words_start",
                      title="كَلِمَاتٌ تَبْدَأُ بِحَرْفِ %s" % _name,
                      subtitle="أَخْتَارُ الْكَلِمَةَ الَّتِي تَبْدَأُ بِحَرْفِ %s مِنْ كِتَابِ الْقِرَاءَة" % _name,
                      questions=6))
        if len(_ends) >= 3:
            _add(dict(_words_common, mode="word_end", stage="words_end",
                      title="كَلِمَاتٌ تَنْتَهِي بِحَرْفِ %s" % _name,
                      subtitle="أَخْتَارُ الْكَلِمَةَ الَّتِي تَنْتَهِي بِحَرْفِ %s مِنْ كِتَابِ الْقِرَاءَة" % _name,
                      questions=6))
        if len(_starts) < 3 and len(_ends) < 3:
            _add(dict(_words_common, title="كَلِمَاتٌ فِيهَا %s" % _name,
                      subtitle="أَخْتَارُ الْكَلِمَةَ الَّتِي فِيهَا حَرْفُ %s مِنْ كِتَابِ الْقِرَاءَة" % _name,
                      questions=6))

# Stage 3 - reading the whole book: mixed madds, complete-the-word, the letter
# train, memory and the five long races.
READING_STAGES = [
    ("مُرَاجَعَةُ الْحُرُوفِ", "أُمَيِّزُ الْحُرُوفَ وَالْمَدُودَ مَعًا", "mixed", "mixed", "hunt", 12),
    ("أُكْمِلُ الْكَلِمَة", "أَخْتَارُ الْمَقْطَعَ النَّاقِصَ فِي الْكَلِمَة", "words", "complete", "complete", 12),
    ("قِطَارُ الْكَلِمَات", "أَرْكَبُ الْكَلِمَةَ مِنْ مَقَاطِعِهَا", "words", "train", "train", 12),
    ("ذَاكِرَةُ الْكَلِمَات", "أَتَذَكَّرُ صَوْتَ الْكَلِمَةِ وَأَخْتَارُهَا", "words", "memory", "memory", 12),
    ("قِرَاءَةُ الْكِتَاب", "أَقْرَأُ كَلِمَاتِ الْكِتَابِ كَامِلَة", "words", "words", "words", 14),
]
for _title, _sub, _madd, _mode, _stage, _q in READING_STAGES:
    _add({"unit": 7, "unit_title": "مُرَاجَعَةُ الْكِتَاب", "letter": "", "letter_name": "",
          "stage": _stage, "mode": _mode, "madd": _madd, "letters": [],
          "title": _title, "subtitle": _sub, "questions": _q,
          "environment": "city", "music": "city"})

for _title, _sub, _madd, _mode, _env, _music, _q, _speed in [
    ("وادي الزيتون", "صيد الحروف في الوادي", "letters", "hunt", "olivermath", "forest", 14, 19.0),
    ("كثبان الصحراء", "أكمل الكلمة على الكثبان", "complete", "complete", "dunas", "desert", 16, 20.5),
    ("جزيرة الفردوس", "قطار الحروف على الشاطئ", "words", "train", "paradiso", "island", 16, 21.5),
    ("ذاكرة الوادي", "تذكّر الصوت واختر", "mixed", "memory", "olivermath", "forest", 16, 22.5),
    ("بطل الحروف", "المرحلة الأخيرة في الصحراء", "words", "words", "dunas", "desert", 20, 24.0),
]:
    _add({"unit": 8, "unit_title": "سِبَاقَاتُ الْبُطُولَة", "letter": "", "letter_name": "",
          "stage": _mode, "mode": _mode, "madd": _madd, "letters": [],
          "title": _title, "subtitle": _sub, "questions": _q,
          "environment": _env, "music": _music, "base_speed": _speed,
          "speed_step": 0.7, "difficulty": 5, "crawl": 0.6})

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
    for letter in SYLLABLE_LETTERS:
        for vid, mark in (("fatha", FATHA), ("damma", DAMMA), ("kasra", KASRA)):
            text = letter + mark
            if letter == "أ" and vid == "kasra":
                text = "إ"
            syllables.append({
                "id": f"short_{vid}_{ord(letter)}",
                "text": text,
                "letter": letter,
                "letter_name": LETTER_NAMES[letter],
                "madd": "short",
                "kind": "short",
                "audio": f"sh_{vid}_{ord(letter)}",
            })
    for m in MADDS:
        for letter in SYLLABLE_LETTERS:
            if letter == MADD_LETTER[m["id"]]:
                continue
            if letter == "أ":
                if m["id"] != "alif":
                    continue
                text = "آ"
            else:
                text = letter + MADD_VOWEL[m["id"]] + MADD_LETTER[m["id"]]
            syllables.append({
                "id": f"{m['id']}_{letter}",
                "text": text,
                "letter": letter,
                "letter_name": LETTER_NAMES[letter],
                "madd": m["id"],
                "kind": "long",
                "audio": f"syl_{m['id']}_{ord(letter)}",
            })

    # Each word records its leading madd syllable so "أكمل الكلمة" can blank it out.
    syll_texts = sorted({sy["text"] for sy in syllables}, key=len, reverse=True)

    def split_lead(word):
        for st in syll_texts:
            if word.startswith(st) and len(word) > len(st):
                return st, word[len(st):]
        return "", word

    book_words = set()
    for texts in BOOK_WORDS.values():
        book_words.update(texts)

    words = []
    seen_words = set()
    for w in WORDS:
        if w[1] not in book_words:
            continue
        lead, rest = split_lead(w[1])
        seen_words.add(w[1])
        words.append({"id": w[0], "text": w[1], "hint": w[2], "madd": w[3],
                      "audio": f"word_{w[0]}", "lead": lead, "rest": rest})

    # One vocabulary set per letter, straight from the book lessons, so a
    # single-letter level only ever shows words that letter appears in.
    for letter, texts in BOOK_WORDS.items():
        for i, text in enumerate(texts):
            if text in seen_words:
                continue
            seen_words.add(text)
            lead, rest = split_lead(text)
            madd = ""
            for sy in syllables:
                if sy["text"] == lead and sy["kind"] == "long":
                    madd = sy["madd"]
                    break
            wid = f"{ord(letter)}_{i}"
            words.append({"id": wid, "text": text,
                          "hint": "كلمة فيها حرف " + LETTER_NAMES.get(letter, letter),
                          "madd": madd, "letter": letter,
                          "audio": f"word_{wid}", "lead": lead, "rest": rest})

    # Which book words start / end with each letter, for the two word-hunt stages.
    word_sets = {}
    known = {w["text"] for w in words}
    for letter in BOOK_LETTERS:
        starts = [t for t in BOOK_START.get(letter, []) if t in known]
        ends = [t for t in BOOK_END.get(letter, []) if t in known]
        if starts or ends:
            word_sets[letter] = {"start": starts, "end": ends}

    data = {
        "meta": {"version": 2, "title": "سباق الحروف العربية", "author": "Arabic Letters Racing"},
        "letters": [{"char": l, "name": LETTER_NAMES[l],
                     "audio": f"letter_{ord(l)}",
                     "forms": letter_forms(l)} for l in BOOK_LETTERS],
        "madds": MADDS + STAGE_MADDS,
        "syllables": syllables,
        "words": words,
        "word_sets": word_sets,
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
            {"id": "cast_find_start", "text": "ابحث عن الكلمة التي تبدأ بالحرف!"},
            {"id": "cast_find_end", "text": "ابحث عن الكلمة التي تنتهي بالحرف!"},
        ] + [
            {"id": "ask_start_%d" % ord(l), "text": "أين الكلمة التي تبدأ بحرف %s؟" % LETTER_NAMES[l]}
            for l in BOOK_LETTERS
        ] + [
            {"id": "ask_end_%d" % ord(l), "text": "أين الكلمة التي تنتهي بحرف %s؟" % LETTER_NAMES[l]}
            for l in BOOK_LETTERS
        ] + [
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
