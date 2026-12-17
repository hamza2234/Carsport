#!/usr/bin/env python3
"""Builds the graded Arabic reading curriculum from the grade-1 book (2027).

Every level covers exactly one letter and states what the pupil learns in it.
The book order comes from the table of contents of
"كتاب القراءة - الأول الابتدائي 2027": six units, four to five letters each.
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets_shared", "data", "curriculum.json")

FATHA, DAMMA, KASRA = "\u064e", "\u064f", "\u0650"
ALIF, WAW, YA = "\u0627", "\u0648", "\u064a"

UNITS = [
    ("أُسْرَتِي", ["ب", "م", "د", "ف"]),
    ("مَدْرَسَتِي", ["ر", "س", "ن", "ت", "ة"]),
    ("وَطَنِي", ["و", "ي", "ق", "ل", "ع"]),
    ("صِحَّتِي وَبِيئَتِي", ["ح", "ش", "ز", "ج", "ص"]),
    ("هِوَايَاتِي وَأَلْعَابِي", ["أ", "ض", "خ", "ث", "ك"]),
    ("العَالَمُ مِنْ حَوْلِي", ["غ", "ه", "ذ", "ظ"]),
]

LETTER_NAMES = {
    "ا": "أَلِف", "أ": "أَلِف", "ب": "بَاء", "ت": "تَاء", "ث": "ثَاء", "ج": "جِيم",
    "ح": "حَاء", "خ": "خَاء", "د": "دَال", "ذ": "ذَال", "ر": "رَاء", "ز": "زَاي",
    "س": "سِين", "ش": "شِين", "ص": "صَاد", "ض": "ضَاد", "ط": "طَاء", "ظ": "ظَاء",
    "ع": "عَيْن", "غ": "غَيْن", "ف": "فَاء", "ق": "قَاف", "ك": "كَاف", "ل": "لَام",
    "م": "مِيم", "ن": "نُون", "ه": "هَاء", "و": "وَاو", "ي": "يَاء", "ة": "تَاء مَرْبُوطَة",
}

# Vocabulary taken from the lessons of each letter in the book.
WORDS = {
    "ب": ["بَاب", "بَابَا", "حَلِيب", "بَطَّة", "بَطِّيخ", "بُرْتُقَال", "بُومَة", "شِبْل", "جُبْ", "طَبْل"],
    "م": ["مَامَا", "مَوْز", "مِفْتَاح", "مِيزَان", "مُرَبَّع", "تَمْر", "قَمْح", "تِمْسَاح", "مَدْرَسَة", "نُمُوّ"],
    "د": ["دَار", "دِيك", "دُبّ", "دُود", "دَرْس", "قِدْر", "هُدْهُد", "مَدْرَسَة", "رَدّ", "وَلَد"],
    "ف": ["فِيل", "فَانُوس", "فَم", "فَرَاشَة", "فَارِس", "خُفَّاش", "فَصْل", "فَقْرَة", "يُوسُف", "فُلْفُل"],
    "ر": ["رُمَّان", "رِيش", "رَأْس", "رَمْل", "رَسْم", "قَمَر", "طَائِر", "بَقَرَة", "رَجُل", "رُزّ"],
    "س": ["سَمَك", "سَحَاب", "سُلَّم", "سَرِير", "مَسْجِد", "شَمْس", "فُسْتَان", "سُوق", "أَسَد", "سِنّ"],
    "ن": ["نَار", "نَحْلَة", "نَجْم", "نَافِذَة", "نَمِر", "لَبَن", "حَنِين", "نُور", "بِنْت", "نَخْلَة"],
    "ت": ["تَمْر", "تُوت", "تِين", "تَاج", "كِتَاب", "بِنْت", "بَيْت", "تَمْسَاح", "تُفَّاح", "تَلْمِيذ"],
    "ة": ["وَرْدَة", "بَقَرَة", "مَدْرَسَة", "حَقِيبَة", "سَمَكَة", "قِطَّة", "شَجَرَة", "نَحْلَة", "زَهْرَة", "بَطَّة"],
    "و": ["وَرْد", "وَلَد", "وَجْه", "وَطَن", "حُوت", "نُور", "جِرْو", "وَرَق", "وَسَام", "دَلْو"],
    "ي": ["يَد", "بَيْت", "دِيك", "فِيل", "عَيْن", "سَرِير", "يَاسَمِين", "بِئْر", "كُرْسِيّ", "نَدِيّ"],
    "ق": ["قَلَم", "قَمَر", "قِرْد", "قِصَّة", "قَلْب", "بُرْتُقَال", "حَدِيقَة", "قَافِلَة", "قُطْن", "قُرْآن"],
    "ل": ["لَيْمُون", "لَبَن", "لُؤْلُؤ", "عِلْم", "قَلَم", "فِيل", "لَيْل", "لَوْح", "لِسَان", "لَحْم"],
    "ع": ["عَيْن", "عِنَب", "عِلْم", "عُصْفُور", "عَصِير", "نَبْع", "شَمْعَة", "عَسَل", "عَائِلَة", "عَزِيز"],
    "ح": ["حُوت", "حِصَان", "حَلِيب", "حَقِيبَة", "حَجَر", "لَحْم", "صَبَاح", "حَبِيب", "حَدِيقَة", "حَجّ"],
    "ش": ["شَمْس", "شَجَرَة", "شَمْعَة", "شَبَكَة", "عُشْب", "رِيش", "شَاطِئ", "شِتَاء", "شَهْر", "شُرُوق"],
    "ز": ["زَيْتُون", "زَرَافَة", "زَهْرَة", "مَوْز", "زَيْت", "مَزْرَعَة", "زِلْزَال", "زُجَاج", "زَبِيب", "زَمِيل"],
    "ج": ["جَمَل", "جَبَل", "جَزَر", "جَدَّة", "ثَلْج", "نَجْمَة", "جَرَس", "جِدَار", "جَيْش", "جَوَاب"],
    "ص": ["صَقْر", "صَابُون", "صُورَة", "صُنْدُوق", "عَصِير", "مِصْبَاح", "صَيْف", "صَبْر", "صَدِيق", "صَخْر"],
    "أ": ["أَسَد", "أَرْنَب", "أَنَانَاس", "أُذُن", "أَرْض", "أَمَل", "أَب", "أُمّ", "أَخ", "أُسْرَة"],
    "ض": ["ضِفْدَع", "ضِرْس", "ضَوْء", "أَرْض", "بَيْضَة", "مَرِيض", "ضَحِك", "ضَبَاب", "ضَرْب", "رَاضِي"],
    "خ": ["خُبْز", "خَرُوف", "خِيَار", "خَيْمَة", "نَخْلَة", "مَطْبَخ", "خَوْخ", "خَلِيل", "خَيْر", "خُطْبَة"],
    "ث": ["ثَعْلَب", "ثَلْج", "ثَوْر", "ثَوْب", "ثَلَاثَة", "مُثَلَّث", "ثَمَرَة", "حَدِيث", "ثَانِيَة", "ثِقَة"],
    "ك": ["كِتَاب", "كَلْب", "كُرَة", "كَأْس", "سَمَكَة", "مَكْتَبَة", "كَرِيم", "كَتِف", "كَبِير", "كَوْكَب"],
    "غ": ["غَزَال", "غُرَاب", "غَيْمَة", "غَوَّاص", "صَغِير", "بَغْل", "غَنَم", "غَرَفَة", "غَالِي", "غُصْن"],
    "ه": ["هُدْهُد", "هِلَال", "هَوَاء", "هَدِيَّة", "نَهْر", "وَجْه", "هَاتِف", "هَرَم", "هَوِيَّة", "هُبُوط"],
    "ذ": ["ذِئْب", "ذَيْل", "ذُرَة", "ذَهَب", "تِلْمِيذ", "حِذَاء", "ذِكْر", "ذِكْرَى", "ذَرَّة", "ذَلِك"],
    "ظ": ["ظَبْي", "ظَرْف", "ظِلّ", "نَظَّارَة", "مِحْفَظَة", "مِظَلَّة", "ظَاهِر", "ظَفَر", "مَنْظَر", "ظَلَام"],
}

PRAISE = ["أَحْسَنْت", "مُمْتَاز", "رَائِع", "بَطَل", "أَنْتَ نَجْم"]


def short_madds(letter):
    return [letter + FATHA, letter + DAMMA, letter + KASRA]


def long_madds(letter):
    return [letter + FATHA + ALIF, letter + DAMMA + WAW, letter + KASRA + YA]


def _letter_pool(letter):
    others = [l for l in LETTER_NAMES if l != letter]
    pool = []
    step = 7
    i = LETTER_NAMES and list(LETTER_NAMES).index(letter) if letter in LETTER_NAMES else 0
    for k in range(1, len(others) + 1):
        pool.append(others[(i * 3 + k * step) % len(others)])
    return pool


def _q(kind, prompt, say, options, answer):
    return {"type": kind, "prompt": prompt, "say": say, "options": options, "answer": answer}


def _letter_questions(letter, count=12):
    pool = _letter_pool(letter)
    out = []
    for i in range(count):
        distract = [pool[(i * 2) % len(pool)], pool[(i * 2 + 1) % len(pool)]]
        opts = [letter] + distract
        pos = i % 3
        opts.insert(pos, opts.pop(0))
        out.append(_q("letter", "أَيْنَ حَرْفُ " + LETTER_NAMES[letter] + "؟", "أَيْنَ حَرْفُ " + LETTER_NAMES[letter],
                      opts, pos))
    return out


def _short_questions(letter, count=12):
    items = short_madds(letter)
    out = []
    for i in range(count):
        ans = items[i % 3]
        opts = [ans] + [o for o in items if o != ans]
        pos = (i // 3) % 3
        opts.insert(pos, opts.pop(0))
        out.append(_q("short", "اسْتَمِعْ ثُمَّ اخْتَرْ: " + ans, ans, opts, pos))
    return out


def _long_questions(letter, count=24):
    items = long_madds(letter)
    out = []
    for i in range(count):
        ans = items[i % 3]
        opts = [ans] + [o for o in items if o != ans]
        pos = (i // 3) % 3
        opts.insert(pos, opts.pop(0))
        out.append(_q("long", "اسْتَمِعْ إِلَى الْمَدِّ ثُمَّ اخْتَرْ: " + ans, ans, opts, pos))
    return out


def _word_questions(letter, count=16):
    words = WORDS[letter]
    others = [w for w in WORDS[letter] if letter not in w] or words
    out = []
    for i in range(count):
        ans = words[i % len(words)]
        a = words[(i + 3) % len(words)]
        b = words[(i + 5) % len(words)]
        if a == ans:
            a = words[(i + 6) % len(words)]
        if b in (ans, a):
            b = words[(i + 7) % len(words)]
        opts = [ans, a, b]
        pos = (i // 2) % 3
        opts.insert(pos, opts.pop(0))
        out.append(_q("word", "أَيُّ كَلِمَةٍ فِيهَا حَرْفُ " + LETTER_NAMES[letter] + "؟", ans, opts, pos))
    return out


def build():
    levels = []
    n = 0
    for unit_idx, (unit_name, letters) in enumerate(UNITS, start=1):
        for letter in letters:
            n += 1
            name = LETTER_NAMES[letter]
            levels.append({
                "id": n, "unit": unit_idx, "unit_name": unit_name, "letter": letter,
                "stage": "letter", "title": "حَرْف " + name,
                "objective": "أَتَعَرَّفُ عَلَى شَكْلِ حَرْفِ " + name + " وَأُمَيِّزُهُ بَيْنَ الْحُرُوف",
                "questions": _letter_questions(letter),
            })
            n += 1
            levels.append({
                "id": n, "unit": unit_idx, "unit_name": unit_name, "letter": letter,
                "stage": "short", "title": "مَدُّ " + name + ": " + " ".join(short_madds(letter)),
                "objective": "أَنْطِقُ " + name + " مَعَ الْحَرَكَاتِ الْقَصِيرَة: " + " ، ".join(short_madds(letter)),
                "questions": _short_questions(letter),
            })
            n += 1
            levels.append({
                "id": n, "unit": unit_idx, "unit_name": unit_name, "letter": letter,
                "stage": "long", "title": "مُدُودُ " + name + ": " + " ".join(long_madds(letter)),
                "objective": "أَقْرَأُ الْمَدَّ الطَّوِيل: " + " ، ".join(long_madds(letter)) + " وَأُمَيِّزُ بَيْنَهَا",
                "questions": _long_questions(letter),
            })
            n += 1
            levels.append({
                "id": n, "unit": unit_idx, "unit_name": unit_name, "letter": letter,
                "stage": "words", "title": "كَلِمَاتُ " + name,
                "objective": "أَقْرَأُ كَلِمَاتٍ فِيهَا حَرْفُ " + name + ": " + " ، ".join(WORDS[letter][:5]),
                "questions": _word_questions(letter),
            })
        n += 1
        levels.append({
            "id": n, "unit": unit_idx, "unit_name": unit_name, "letter": "",
            "stage": "review", "title": "مُرَاجَعَةُ الْوَحْدَةِ " + str(unit_idx) + ": " + unit_name,
            "objective": "أُرَاجِعُ حُرُوفَ الْوَحْدَة: " + " ، ".join(letters),
            "questions": _review_questions(letters),
        })
    return {
        "book": "كِتَابُ الْقِرَاءَة - الْأَوَّلُ الِابْتِدَائِيّ 2027",
        "units": [{"id": i, "name": name, "letters": letters}
                  for i, (name, letters) in enumerate(UNITS, start=1)],
        "levels": levels,
    }


def _review_questions(letters, count=18):
    out = []
    for i in range(count):
        letter = letters[i % len(letters)]
        out.extend(_long_questions(letter, 1))
    for i, q in enumerate(out):
        if i % 2 == 0:
            q["prompt"] = "مُرَاجَعَة: " + q["prompt"]
    return out


def main():
    data = build()
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    print("levels:", len(data["levels"]))
    print("questions:", sum(len(l["questions"]) for l in data["levels"]))


if __name__ == "__main__":
    main()
