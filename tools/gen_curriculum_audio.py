#!/usr/bin/env python3
"""Generates the Arabic voice clips for every curriculum item.

Outputs MP3 (used by the Godot build) and OGG (used by the SuperTuxKart build)
so both projects share one voice set.
"""
import asyncio
import json
import os
import re
import subprocess
import sys

import edge_tts
import imageio_ffmpeg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CURRICULUM = os.path.join(ROOT, "assets_shared", "data", "curriculum.json")
OUT_MP3 = os.path.join(ROOT, "assets_shared", "audio", "curriculum")
OUT_OGG = os.path.join(ROOT, "stk", "data", "learning", "audio")
VOICE = "ar-SA-ZariyahNeural"
RATE = "-10%"

TRANSLIT = {
    "ا": "a", "أ": "a2", "ب": "b", "ت": "t", "ث": "th", "ج": "j", "ح": "h", "خ": "kh",
    "د": "d", "ذ": "dh", "ر": "r", "ز": "z", "س": "s", "ش": "sh", "ص": "sad", "ض": "dad",
    "ط": "ta", "ظ": "za", "ع": "ayn", "غ": "gh", "ف": "f", "ق": "q", "ك": "k", "ل": "l",
    "م": "m", "ن": "n", "ه": "ha", "و": "w", "ي": "y", "ة": "ta_marbuta",
}
VOWEL_SLUG = {"\u064e": "fatha", "\u064f": "damma", "\u0650": "kasra"}


def slug(text):
    out = []
    for ch in text:
        if ch in TRANSLIT:
            out.append(TRANSLIT[ch])
        elif ch in VOWEL_SLUG:
            out.append(VOWEL_SLUG[ch])
        elif ch == "\u0652":
            out.append("sukun")
        elif ch in ("\u0640", " ", "\u00a0"):
            out.append("_")
        elif ch.isascii() and ch.isalnum():
            out.append(ch)
    s = re.sub(r"_+", "_", "".join(out)).strip("_")
    return s or "clip"


def collect():
    data = json.load(open(CURRICULUM, encoding="utf-8"))
    texts = {}
    for level in data["levels"]:
        texts["level_%d_title" % level["id"]] = level["title"]
        texts["level_%d_objective" % level["id"]] = level["objective"]
        for q in level["questions"]:
            key = "q_" + slug(q["say"])
            texts.setdefault(key, q["say"])
    for praise in ["أَحْسَنْت", "مُمْتَاز", "رَائِع", "بَطَل", "أَنْتَ نَجْم"]:
        texts.setdefault("praise_" + slug(praise), praise)
    return texts


async def synth(text, path):
    comm = edge_tts.Communicate(text, VOICE, rate=RATE)
    await comm.save(path)


async def main():
    os.makedirs(OUT_MP3, exist_ok=True)
    os.makedirs(OUT_OGG, exist_ok=True)
    texts = collect()
    ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    pending = [(k, t) for k, t in sorted(texts.items())
               if not os.path.exists(os.path.join(OUT_MP3, k + ".mp3"))]
    done = len(texts) - len(pending)
    sem = asyncio.Semaphore(8)

    async def one(key, text):
        async with sem:
            try:
                await synth(text, os.path.join(OUT_MP3, key + ".mp3"))
            except Exception as exc:
                print("FAIL", key, exc, file=sys.stderr)

    for i in range(0, len(pending), 16):
        await asyncio.gather(*[one(k, t) for k, t in pending[i:i + 16]])
        done += len(pending[i:i + 16])
        print("...", done, "/", len(texts), flush=True)

    for key in texts:
        mp3 = os.path.join(OUT_MP3, key + ".mp3")
        ogg = os.path.join(OUT_OGG, key + ".ogg")
        if os.path.exists(mp3) and not os.path.exists(ogg):
            subprocess.run([ffmpeg, "-y", "-loglevel", "error", "-i", mp3,
                            "-c:a", "libvorbis", "-q:a", "4", ogg], check=False)
    print("CLIPS", done, "of", len(texts))


if __name__ == "__main__":
    asyncio.run(main())
