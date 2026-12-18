#!/usr/bin/env python3
"""Re-records the syllable clips and keeps only takes whose vowel is right.

The neural voice sometimes rushes or flattens an isolated short vowel, which
makes a madd (بَا / بُو / بِي) sound the same as its short form (بَ / بُ / بِ).
Each syllable is therefore spoken at three speeds and the take that keeps the
vowel of its diacritic - checked by measuring the formants and the vowel
length - is the one written back to the voice pack.
"""
import argparse, asyncio, json, os, shutil, sys, tempfile

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(ROOT, "assets_shared")
VOICE_DIR = os.path.join(SHARED, "audio", "voice")
GAME_VOICE = os.path.join(ROOT, "godot", "ArabicLettersRacing", "assets", "audio", "voice")
VOICE = "ar-SA-ZariyahNeural"
SR = 16000
RATES = ["-14%", "-24%", "-34%"]

FATHA, DAMMA, KASRA = "\u064e", "\u064f", "\u0650"
ALIF, WAW, YA = "\u0627", "\u0648", "\u064a"

# formant window and vowel length expected for every diacritic
EXPECT = {
    FATHA: {"f1": (420.0, 1050.0), "f2": (1000.0, 2450.0), "span": (0.07, 0.34)},
    DAMMA: {"f2": (650.0, 1750.0), "span": (0.07, 0.34)},
    KASRA: {"f2": (1550.0, 2750.0), "span": (0.07, 0.34)},
    ALIF: {"f1": (520.0, 1250.0), "span": (0.20, 0.90)},
    WAW: {"f2": (500.0, 1150.0), "span": (0.18, 0.90)},
    YA: {"f2": (2100.0, 3300.0), "span": (0.18, 0.90)},
}


# --------------------------------------------------------------------- analysis
def _decode(path):
    import miniaudio
    dec = miniaudio.decode_file(path, output_format=miniaudio.SampleFormat.FLOAT32,
                                nchannels=1, sample_rate=SR)
    return np.frombuffer(bytes(dec.samples), dtype=np.float32).copy()


def _lpc(x, order=12):
    x = (x - x.mean()) * np.hamming(len(x))
    r = np.correlate(x, x, mode="full")[len(x) - 1:]
    if r[0] <= 0:
        return None
    a = np.zeros(order + 1)
    a[0] = 1.0
    e = r[0] * 1.0001
    for i in range(1, order + 1):
        k = -(r[i] + np.dot(a[1:i], r[i - 1:0:-1])) / e
        a[1:i + 1] = a[1:i + 1] + k * a[i - 1::-1][:i]
        e *= (1 - k * k)
    return a


def _formants(seg):
    a = _lpc(seg)
    if a is None:
        return []
    roots = np.roots(a)
    roots = roots[np.imag(roots) > 0.02]
    freqs = np.sort(np.angle(roots) * SR / (2 * np.pi))
    return [f for f in freqs if 200 < f < 3400]


def measure(path):
    """Returns (F1, F2, vowel_seconds) of the steadiest vowel in the clip."""
    x = _decode(path)
    win, hop = 320, 160
    n = max(0, 1 + (len(x) - win) // hop)
    if n < 4:
        return 0.0, 0.0, 0.0
    rms, f1s, f2s, per = [], [], [], []
    for i in range(n):
        f = x[i * hop:i * hop + win]
        rms.append(float(np.sqrt(np.mean(f ** 2))))
        fc = f - f.mean()
        r = np.correlate(fc, fc, mode="full")[len(fc) - 1:]
        lo, hi = int(SR / 400), int(SR / 70)
        per.append(float(r[lo:hi].max() / r[0]) if r[0] > 1e-9 and hi < len(r) else 0.0)
        fs = _formants(fc) if per[-1] > 0.45 else []
        f1s.append(fs[0] if len(fs) > 0 else 0.0)
        f2s.append(fs[1] if len(fs) > 1 else 0.0)
    peak = max(rms)
    voiced = [i for i in range(n) if per[i] > 0.45 and rms[i] > 0.12 * peak and f2s[i] > 0]
    if not voiced:
        return 0.0, 0.0, 0.0
    med2 = float(np.median([f2s[i] for i in voiced]))
    keep = [i for i in voiced if abs(f2s[i] - med2) <= 280.0]
    best, cur, prev = (0, 0), 0, None
    for i in keep:
        cur = cur + 1 if prev is not None and i == prev + 1 else 1
        if cur > best[1] - best[0]:
            best = (i - cur + 1, i + 1)
        prev = i
    mid = (best[0] + best[1]) // 2
    f1 = float(np.median([f1s[i] for i in keep if f1s[i] > 0] or [0.0]))
    return f1, med2, (best[1] - best[0]) * hop / SR


def score(kind, f1, f2, span):
    """Number of failed checks; 0 means the vowel matches the diacritic."""
    rule = EXPECT[kind]
    bad = 0
    if "f1" in rule and not (rule["f1"][0] <= f1 <= rule["f1"][1]):
        bad += 1
    if "f2" in rule and not (rule["f2"][0] <= f2 <= rule["f2"][1]):
        bad += 1
    if not (rule["span"][0] <= span <= rule["span"][1]):
        bad += 1
    return bad


def kind_of(text):
    return text[-1] if text and text[-1] in EXPECT else None


# --------------------------------------------------------------------- synthesis
async def _say(text, rate, out):
    import edge_tts
    for attempt in range(4):
        try:
            await edge_tts.Communicate(text, VOICE, rate=rate).save(out)
            if os.path.getsize(out) > 1200:
                return True
        except Exception:
            await asyncio.sleep(1.5 * (attempt + 1))
    return False


def _trim(src, dst):
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    from gen_audio import trim_and_normalize
    shutil.copyfile(src, dst)
    return trim_and_normalize(dst)


async def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0, help="only the first N syllables")
    ap.add_argument("--report", default=os.path.join(ROOT, "tools", "syllable_qc.json"))
    args = ap.parse_args()

    data = json.load(open(os.path.join(SHARED, "data", "content.json"), encoding="utf-8"))
    items = [s for s in data["syllables"] if kind_of(s["text"])]
    if args.limit:
        items = items[:args.limit]

    tmp = tempfile.mkdtemp(prefix="syl_")
    report = []
    for s in items:
        kind = kind_of(s["text"])
        best = None
        for rate in RATES:
            raw = os.path.join(tmp, f"{s['audio']}_{rate.strip('%')}.mp3")
            if not await _say(s["text"], rate, raw):
                continue
            trimmed = os.path.join(tmp, f"t_{s['audio']}_{rate.strip('%')}.mp3")
            if not _trim(raw, trimmed):
                continue
            f1, f2, span = measure(trimmed)
            bad = score(kind, f1, f2, span)
            if best is None or bad < best["bad"] or (
                    bad == best["bad"] and span > best["span"]):
                best = {"bad": bad, "rate": rate, "f1": f1, "f2": f2, "span": span, "file": trimmed}
            if bad == 0:
                break
        if best is None:
            report.append({"audio": s["audio"], "text": s["text"], "ok": False, "error": "no take"})
            print(f"MISS {s['text']} {s['audio']}")
            continue
        target = os.path.join(VOICE_DIR, f"{s['audio']}.mp3")
        keep_old = False
        if best["bad"] > 0 and os.path.exists(target):
            o1, o2, ospan = measure(target)
            keep_old = score(kind, o1, o2, ospan) <= best["bad"]
        if not keep_old:
            shutil.copyfile(best["file"], target)
        report.append({
            "audio": s["audio"], "text": s["text"], "ok": best["bad"] == 0,
            "rate": best["rate"], "F1": round(best["f1"]), "F2": round(best["f2"]),
            "vowel": round(best["span"], 2), "kept_old": keep_old,
        })
        print(f"{'OK  ' if best['bad'] == 0 else 'WEAK'} {s['text']:4s} {s['audio']:18s} "
              f"rate={best['rate']:>4s} F1={best['f1']:4.0f} F2={best['f2']:4.0f} vowel={best['span']:.2f}s")

    shutil.rmtree(tmp, ignore_errors=True)
    json.dump(report, open(args.report, "w"), ensure_ascii=False, indent=1)
    ok = sum(1 for r in report if r.get("ok"))
    print(f"\n{ok}/{len(report)} clips match their diacritic; report -> {args.report}")


if __name__ == "__main__":
    asyncio.run(main())
