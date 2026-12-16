#!/usr/bin/env python3
"""Generates every audio asset: Arabic neural TTS voice pack + procedural SFX/music."""
import asyncio, json, math, os, random, struct, wave

import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(ROOT, "assets_shared")
VOICE_DIR = os.path.join(SHARED, "audio", "voice")
SFX_DIR = os.path.join(SHARED, "audio", "sfx")
SR = 22050
VOICE = "ar-SA-ZariyahNeural"


# ----------------------------------------------------------------------------- TTS
def tts_jobs():
    data = json.load(open(os.path.join(SHARED, "data", "content.json"), encoding="utf-8"))
    jobs = []
    for s in data["syllables"]:
        jobs.append((s["audio"], s["text"], "-10%"))
    for l in data["letters"]:
        jobs.append((l["audio"], str(l["name"]), "-10%"))
    for w in data["words"]:
        jobs.append((w["audio"], w["text"], "-8%"))
    for u in data["ui_audio"]:
        jobs.append((u["id"], u["text"], "-4%"))
    for entry in data["names"]:
        name = entry["name"] if isinstance(entry, dict) else str(entry)
        girl = isinstance(entry, dict) and entry.get("gender") == "girl"
        voc = "أحسنتِ يا" if girl else "أحسنتَ يا"
        voc2 = "ممتازة يا" if girl else "ممتاز يا"
        jobs.append((f"praise_{name}", f"{voc} {name}", "-4%"))
        jobs.append((f"great_{name}", f"{voc2} {name}", "-4%"))
    # Clear "ask" clips: repeat the target twice and say where to go.
    for s2 in data["syllables"]:
        t = s2["text"]
        jobs.append((f"ask_{s2['audio']}", f"{t}، {t}. اذهب إلى طريق {t}", "-12%"))
    for w in data["words"]:
        t = w["text"]
        jobs.append((f"ask_{w['audio']}", f"أين كلمة {t}؟ {t}، {t}. اذهب إلى كلمة {t}", "-10%"))
    for l2 in data["letters"]:
        n = str(l2["name"])
        jobs.append((f"ask_{l2['audio']}", f"أين حرف {n}؟ اذهب إلى حرف {n}، {n}", "-10%"))
    for lv in data["levels"]:
        jobs.append((f"level_{lv['id']}", f"المرحلة {lv['id']}، {lv['title']}", "-6%"))
    return jobs



# ----------------------------------------------------------------------------- trim
def trim_and_normalize(path, head_ms=40, tail_ms=140, peak=0.89):
    """Trims TTS padding and levels the clip so queue playback has no dead air."""
    import miniaudio
    try:
        dec = miniaudio.decode_file(path, output_format=miniaudio.SampleFormat.SIGNED16,
                                    nchannels=1, sample_rate=SR)
    except Exception:
        return False
    data = np.frombuffer(bytes(dec.samples), dtype=np.int16).astype(np.float32) / 32768.0
    if data.size < 100:
        return False
    win = 256
    env = np.sqrt(np.convolve(data ** 2, np.ones(win) / win, mode="same"))
    thr = max(env.max() * 0.045, 0.004)
    voiced = np.where(env > thr)[0]
    if voiced.size == 0:
        return False
    start = max(0, voiced[0] - int(SR * head_ms / 1000))
    end = min(data.size, voiced[-1] + int(SR * tail_ms / 1000))
    clip = data[start:end]
    m = float(np.abs(clip).max())
    if m > 1e-4:
        clip = clip * (peak / m)
    import lameenc
    enc = lameenc.Encoder()
    enc.set_bit_rate(48)
    enc.set_in_sample_rate(SR)
    enc.set_channels(1)
    enc.set_quality(2)
    mp3 = enc.encode((clip * 32767).astype(np.int16).tobytes())
    mp3 += enc.flush()
    with open(path, "wb") as f:
        f.write(bytes(mp3))
    return True


async def synth_all():
    import edge_tts
    os.makedirs(VOICE_DIR, exist_ok=True)
    jobs = tts_jobs()
    sem = asyncio.Semaphore(4)
    failed = []

    async def one(name, text, rate):
        out = os.path.join(VOICE_DIR, f"{name}.mp3")
        if os.path.exists(out) and os.path.getsize(out) > 1500:
            return
        for attempt in range(4):
            try:
                async with sem:
                    await edge_tts.Communicate(text, VOICE, rate=rate).save(out)
                if os.path.getsize(out) > 1200:
                    return
            except Exception:
                await asyncio.sleep(1.5 * (attempt + 1))
        failed.append(name)

    await asyncio.gather(*(one(n, t, r) for n, t, r in jobs))
    print(f"tts: {len(jobs)} clips, {len(failed)} failed")
    if failed:
        print("failed:", failed[:10])

    marker = os.path.join(VOICE_DIR, ".trimmed.json")
    done = set(json.load(open(marker)) if os.path.exists(marker) else [])
    trimmed = 0
    for n, _t, _r in jobs:
        if n in done:
            continue
        if trim_and_normalize(os.path.join(VOICE_DIR, f"{n}.mp3")):
            done.add(n)
            trimmed += 1
    with open(marker, "w") as f:
        json.dump(sorted(done), f)
    print(f"trimmed {trimmed} new clips ({len(done)} total)")


# ----------------------------------------------------------------------------- SFX
def env(n, attack=0.005, decay=0.5, power=2.0):
    t = np.linspace(0, 1, n)
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    d = np.power(1 - t, power) * np.exp(-t * decay * 3)
    return a * d


def tone(freq, dur, sr=SR, wave_type="sine", detune=0.0):
    n = int(dur * sr)
    t = np.arange(n) / sr
    ph = 2 * np.pi * freq * t
    if wave_type == "sine":
        y = np.sin(ph)
    elif wave_type == "square":
        y = np.sign(np.sin(ph)) * 0.6
    elif wave_type == "saw":
        y = 2 * ((freq * t) % 1.0) - 1
    else:
        y = np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.15 * np.sin(3 * ph)
    if detune:
        y = 0.5 * y + 0.5 * np.sin(2 * np.pi * (freq * (1 + detune)) * t)
    return y


def save_wav(path, y, sr=SR):
    y = np.clip(y, -1.0, 1.0)
    data = (y * 32000).astype("<i2").tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(data)


def add(buf, y, at):
    i = int(at * SR)
    end = min(len(buf), i + len(y))
    if end > i:
        buf[i:end] += y[: end - i]


def make_sfx():
    os.makedirs(SFX_DIR, exist_ok=True)
    rng = np.random.default_rng(7)

    # engine loop: seamless, 2 s
    dur = 2.0
    n = int(dur * SR)
    t = np.arange(n) / SR
    base = 52.0  # 104 cycles in 2 s -> seamless
    y = np.zeros(n)
    for k, amp in enumerate([1.0, 0.5, 0.3, 0.18, 0.1], start=1):
        y += amp * np.sin(2 * np.pi * base * k * t + 0.4 * k)
    y += 0.18 * np.sin(2 * np.pi * 26 * t)
    lfo = 1 + 0.06 * np.sin(2 * np.pi * 4 * t)
    noise = rng.normal(0, 0.05, n)
    # fade the noise edges so the loop point is silent-clean
    y = (y * lfo + noise) * 0.22
    save_wav(os.path.join(SFX_DIR, "engine_loop.wav"), y)

    # success chime
    buf = np.zeros(int(1.1 * SR))
    for i, f in enumerate([523.25, 659.25, 783.99, 1046.5]):
        seg = tone(f, 0.7, wave_type="bell") * env(int(0.7 * SR), 0.004, 0.9, 2.2) * 0.45
        add(buf, seg, i * 0.075)
    save_wav(os.path.join(SFX_DIR, "success.wav"), buf)

    # fail buzz
    buf = np.zeros(int(0.75 * SR))
    for i, f in enumerate([220.0, 164.8]):
        seg = tone(f, 0.4, wave_type="square") * env(int(0.4 * SR), 0.01, 0.6, 1.6) * 0.4
        add(buf, seg, i * 0.18)
    save_wav(os.path.join(SFX_DIR, "fail.wav"), buf)

    # whoosh (lane change)
    n = int(0.42 * SR)
    t = np.arange(n) / n
    noise = rng.normal(0, 1, n)
    kernel = np.hanning(64)
    noise = np.convolve(noise, kernel / kernel.sum(), mode="same")
    sweep = np.sin(2 * np.pi * (300 + 900 * t) * t) * 0.25
    y = (noise * 0.8 + sweep) * np.sin(np.pi * t) ** 1.4 * 0.55
    save_wav(os.path.join(SFX_DIR, "whoosh.wav"), y)

    # star / coin ping
    buf = np.zeros(int(0.55 * SR))
    for i, f in enumerate([1318.5, 1760.0]):
        seg = tone(f, 0.35, wave_type="bell") * env(int(0.35 * SR), 0.003, 1.2, 2.5) * 0.35
        add(buf, seg, i * 0.06)
    save_wav(os.path.join(SFX_DIR, "star.wav"), buf)

    # click
    n = int(0.07 * SR)
    y = tone(880, 0.07, wave_type="square") * env(n, 0.002, 1.0, 2.0) * 0.3
    save_wav(os.path.join(SFX_DIR, "click.wav"), y)

    # crash
    n = int(0.6 * SR)
    t = np.arange(n) / SR
    noise = rng.normal(0, 1, n)
    kernel = np.hanning(24)
    noise = np.convolve(noise, kernel / kernel.sum(), mode="same")
    thud = np.sin(2 * np.pi * 70 * t * (1 - 0.5 * t)) * np.exp(-t * 9)
    y = (noise * 0.55 * np.exp(-t * 7) + thud * 0.9) * 0.8
    save_wav(os.path.join(SFX_DIR, "crash.wav"), y)

    # countdown beep
    n = int(0.25 * SR)
    y = tone(660, 0.25, wave_type="square") * env(n, 0.004, 0.8, 1.5) * 0.32
    save_wav(os.path.join(SFX_DIR, "beep.wav"), y)

    # reward fanfare
    buf = np.zeros(int(1.6 * SR))
    notes = [(523.25, 0.0), (659.25, 0.12), (783.99, 0.24), (1046.5, 0.36), (1318.5, 0.55)]
    for f, at in notes:
        seg = tone(f, 0.75, wave_type="bell") * env(int(0.75 * SR), 0.004, 0.8, 2.0) * 0.4
        add(buf, seg, at)
    save_wav(os.path.join(SFX_DIR, "reward.wav"), buf)

    # music loop: 8 bars, 100 bpm, cheerful
    bpm = 100
    beat = 60.0 / bpm
    bars = 8
    total = int(bars * 4 * beat * SR) + 1
    buf = np.zeros(total)
    chords = [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63],
              [196.0, 246.94, 293.66], [164.81, 196.0, 246.94]]
    melody = [523.25, 0, 659.25, 587.33, 523.25, 0, 440.0, 0,
              493.88, 0, 587.33, 523.25, 440.0, 0, 392.0, 0,
              523.25, 587.33, 659.25, 783.99, 659.25, 587.33, 523.25, 0,
              440.0, 493.88, 523.25, 440.0, 392.0, 0, 0, 0]
    for bar in range(bars):
        ch = chords[bar % 4]
        for k, f in enumerate(ch):
            seg = tone(f * 2, beat * 3.6, wave_type="sine") * env(int(beat * 3.6 * SR), 0.02, 0.5, 1.2) * 0.10
            add(buf, seg, bar * 4 * beat)
        for b in range(4):
            seg = tone(ch[0] / 2, beat * 0.9, wave_type="sine") * env(int(beat * 0.9 * SR), 0.005, 1.4, 1.8) * 0.16
            add(buf, seg, (bar * 4 + b) * beat)
        for b in range(0, 4):
            m = melody[(bar * 4 + b) % len(melody)]
            if m:
                seg = tone(m, beat * 1.6, wave_type="bell") * env(int(beat * 1.6 * SR), 0.006, 0.9, 1.6) * 0.12
                add(buf, seg, (bar * 4 + b) * beat)
        # soft hat
        for b in range(8):
            n = int(0.05 * SR)
            hat = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (0.012 * SR)) * 0.05
            add(buf, hat, (bar * 4 + b * 0.5) * beat)
    y = buf[: total - 1]
    y = np.tanh(y * 1.1) * 0.75
    save_wav(os.path.join(SFX_DIR, "music_loop.wav"), y)

    for name, cfg in MUSIC_TRACKS.items():
        make_music_track(dict(cfg, name=name))
    print("sfx written:", sorted(os.listdir(SFX_DIR)))


# ------------------------------------------------------------------ world music
# Each world gets its own short loop: different tempo, scale and timbre.
MUSIC_TRACKS = {
    "city": dict(bpm=104, root=220.0, scale=[0, 2, 4, 7, 9], lead="bell", bass=0.18, hat=0.05, pad=0.10),
    "forest": dict(bpm=88, root=196.0, scale=[0, 2, 3, 7, 8], lead="sine", bass=0.14, hat=0.03, pad=0.13),
    "desert": dict(bpm=96, root=174.61, scale=[0, 1, 4, 5, 7], lead="bell", bass=0.16, hat=0.04, pad=0.11),
    "island": dict(bpm=112, root=261.63, scale=[0, 2, 4, 5, 7], lead="bell", bass=0.15, hat=0.06, pad=0.09),
    "snow": dict(bpm=80, root=233.08, scale=[0, 2, 3, 5, 7], lead="sine", bass=0.13, hat=0.02, pad=0.14),
}


def make_music_track(cfg):
    """Renders a seamless 8 bar loop using the world's scale and tempo."""
    rng = np.random.default_rng(abs(hash(cfg["lead"])) % 9973)
    beat = 60.0 / cfg["bpm"]
    bars = 8
    total = int(bars * 4 * beat * SR) + 1
    buf = np.zeros(total)
    root = cfg["root"]
    steps = cfg["scale"]
    semi = [2 ** (n / 12.0) for n in steps]
    chords = []
    for i in range(4):
        base = semi[(i * 2) % len(semi)]
        chords.append([root * base, root * base * 1.2, root * base * 1.5])
    melody = []
    for i in range(32):
        if i % 4 == 3:
            melody.append(0.0)
        else:
            melody.append(root * 2 * semi[(i * 3 + (i // 4)) % len(semi)] * (2 if i % 8 >= 4 else 1))
    for bar in range(bars):
        ch = chords[bar % 4]
        for f in ch:
            seg = tone(f * 2, beat * 3.6, wave_type="sine") * env(int(beat * 3.6 * SR), 0.02, 0.5, 1.2) * cfg["pad"]
            add(buf, seg, bar * 4 * beat)
        for b in range(4):
            seg = tone(ch[0] / 2, beat * 0.9, wave_type="sine") * env(int(beat * 0.9 * SR), 0.005, 1.4, 1.8) * cfg["bass"]
            add(buf, seg, (bar * 4 + b) * beat)
        for b in range(4):
            m = melody[(bar * 4 + b) % len(melody)]
            if m:
                seg = tone(m, beat * 1.6, wave_type=cfg["lead"]) * env(int(beat * 1.6 * SR), 0.006, 0.9, 1.6) * 0.12
                add(buf, seg, (bar * 4 + b) * beat)
        for b in range(8):
            n = int(0.05 * SR)
            hat = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (0.012 * SR)) * cfg["hat"]
            add(buf, hat, (bar * 4 + b * 0.5) * beat)
    y = np.tanh(buf[: total - 1] * 1.1) * 0.75
    save_wav(os.path.join(SFX_DIR, "music_%s.wav" % cfg["name"]), y)


if __name__ == "__main__":
    asyncio.run(synth_all())
    make_sfx()
