#!/usr/bin/env python3
"""Builds the shared Arabic content database used by both the Unity and Godot builds."""
import json, os, unicodedata

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets_shared", "data", "content.json")

FATHA, DAMMA, KASRA = "\u064e", "\u064f", "\u0650"
ALIF, WAW, YA = "\u0627", "\u0648", "\u064a"

LETTERS = ["ب", "ت", "ث", "ج", "ح", "خ", "د", "ر", "س", "م"]
LETTER_NAMES = {
    "ب": "باء", "ت": "تاء", "ث": "ثاء", "ج": "جيم", "ح": "حاء",
    "خ": "خاء", "د": "دال", "ر": "راء", "س": "سين", "م": "ميم",
}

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
    "محمد", "أحمد", "علي", "عمر", "يوسف", "خالد", "سلمان", "عبدالله", "فيصل",
    "نواف", "راشد", "سعيد", "طارق", "كريم", "آدم", "زيد", "حمزة", "مصطفى",
    "إبراهيم", "ماجد", "سارة", "فاطمة", "مريم", "نورة", "ليلى", "هند", "ريم",
    "جنى", "لمى", "دانة", "شهد", "أمل", "هدى", "سلمى", "رنا", "ياسمين",
    "ملك", "رقية", "أسيل", "جود", "لين", "تالا", "إيمان", "عائشة", "خديجة",
    "بتول", "ميار", "رغد", "هيا", "نايا",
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

LEVELS = [
    {"id": 1, "title": "المد بالألف", "subtitle": "بَا تَا ثَا", "madd": "alif",
     "environment": "city", "questions": 8, "base_speed": 13.0, "speed_step": 0.7,
     "difficulty": 1, "prompt_audio": "ui_prompt_alif"},
    {"id": 2, "title": "المد بالواو", "subtitle": "بُو تُو ثُو", "madd": "waw",
     "environment": "desert", "questions": 8, "base_speed": 15.0, "speed_step": 0.8,
     "difficulty": 2, "prompt_audio": "ui_prompt_waw"},
    {"id": 3, "title": "المد بالياء", "subtitle": "بِي تِي ثِي", "madd": "ya",
     "environment": "forest", "questions": 8, "base_speed": 17.0, "speed_step": 0.9,
     "difficulty": 3, "prompt_audio": "ui_prompt_ya"},
    {"id": 4, "title": "التمييز بين المدود", "subtitle": "ألف • واو • ياء", "madd": "mixed",
     "environment": "highway", "questions": 10, "base_speed": 19.0, "speed_step": 1.0,
     "difficulty": 4, "prompt_audio": "ui_prompt_mixed"},
    {"id": 5, "title": "الكلمات والمقاطع", "subtitle": "كلمات عربية", "madd": "words",
     "environment": "city_night", "questions": 10, "base_speed": 21.0, "speed_step": 1.0,
     "difficulty": 5, "prompt_audio": "ui_prompt_words"},
]

CARS = [
    {"id": "falcon", "name": "الصقر", "color": "#E53935", "accent": "#FFD54F", "unlock_stars": 0},
    {"id": "sahara", "name": "الصحراء", "color": "#FB8C00", "accent": "#FFFFFF", "unlock_stars": 6},
    {"id": "ocean", "name": "المحيط", "color": "#1E88E5", "accent": "#00E5FF", "unlock_stars": 12},
    {"id": "forest", "name": "الغابة", "color": "#2E7D32", "accent": "#C6FF00", "unlock_stars": 20},
    {"id": "royal", "name": "الملكي", "color": "#6A1B9A", "accent": "#FFD700", "unlock_stars": 30},
]


def build():
    syllables = []
    for m in MADDS:
        for letter in LETTERS:
            text = letter + MADD_VOWEL[m["id"]] + MADD_LETTER[m["id"]]
            syllables.append({
                "id": f"{m['id']}_{letter}",
                "text": text,
                "letter": letter,
                "letter_name": LETTER_NAMES[letter],
                "madd": m["id"],
                "audio": f"syl_{m['id']}_{ord(letter)}",
            })

    words = [{"id": w[0], "text": w[1], "hint": w[2], "madd": w[3], "audio": f"word_{w[0]}"}
             for w in WORDS]

    data = {
        "meta": {"version": 1, "title": "سباق الحروف العربية", "author": "Arabic Letters Racing"},
        "letters": [{"char": l, "name": LETTER_NAMES[l]} for l in LETTERS],
        "madds": MADDS,
        "syllables": syllables,
        "words": words,
        "levels": LEVELS,
        "cars": CARS,
        "names": NAMES,
        "ui_audio": [{"id": i, "text": t} for i, t in UI_AUDIO],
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
        },
    }

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print(f"wrote {OUT}: {len(syllables)} syllables, {len(words)} words, {len(LEVELS)} levels")


if __name__ == "__main__":
    build()
