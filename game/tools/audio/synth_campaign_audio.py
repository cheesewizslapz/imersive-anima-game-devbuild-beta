"""Studio-original campaign sound library, synthesised from scratch (build-1-40 audio pass 1, 2026-10-23).

No recordings and no outside samples: every sound is made here from noise, oscillators, filters and a generated
reverb, so there is no licence to track (studio original, logged in studio/ASSET-LICENCES.md). PROVISIONAL quality:
readable placeholder layers in the canon audio direction (chapter 11: a preparatory enemy sound followed by a spatial
impact; each place its own small vocabulary of water, tools, foliage, stone and distant creatures). Tyler or a sound
designer replaces any file later under the same name.

Usage:  python -I tools/audio/synth_campaign_audio.py [out_dir]     (default: assets/audio/campaign next to this tool)
Needs numpy, scipy and ffmpeg (Ogg Vorbis). Deterministic: every sound has its own seed, so a rerun is byte-stable
apart from the encoder.
"""
import os, subprocess, sys, tempfile
import numpy as np
from scipy import signal
from scipy.io import wavfile

SR = 44100
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'assets', 'audio', 'campaign')


# --- building blocks --------------------------------------------------------------------------------------------------

def t_axis(sec):
    return np.arange(int(sec * SR)) / SR


def rng(seed):
    return np.random.default_rng(seed)


def white(n, r):
    return r.standard_normal(n)


def pink(n, r):
    # Voss-McCartney approximation through a filter bank (Paul Kellet's coefficients)
    w = r.standard_normal(n)
    b = [0.049922035, -0.095993537, 0.050612699, -0.004408786]
    a = [1, -2.494956002, 2.017265875, -0.522189400]
    return signal.lfilter(b, a, w) * 8.0


def brown(n, r):
    x = np.cumsum(r.standard_normal(n))
    x = signal.lfilter([1, -1], [1, -0.995], x)
    return x / (np.max(np.abs(x)) + 1e-9)


def bp(x, lo, hi, order=2):
    sos = signal.butter(order, [lo, hi], btype='band', fs=SR, output='sos')
    return signal.sosfilt(sos, x)


def lp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, btype='low', fs=SR, output='sos'), x)


def hp(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, btype='high', fs=SR, output='sos'), x)


def env_ad(n, a, d, curve=4.0):
    """Attack (s) then exponential decay over the rest; d = decay time constant scale."""
    t = np.arange(n) / SR
    e = np.where(t < a, t / max(a, 1e-4), np.exp(-(t - a) * curve / max(d, 1e-4)))
    return e


def adsr(n, a, d, s, r):
    t = np.arange(n) / SR
    total = n / SR
    e = np.ones(n) * s
    e[t < a] = t[t < a] / max(a, 1e-4)
    m = (t >= a) & (t < a + d)
    e[m] = 1 - (1 - s) * (t[m] - a) / max(d, 1e-4)
    m = t > total - r
    e[m] *= (total - t[m]) / max(r, 1e-4)
    return e


def sweep(f0, f1, sec, shape='exp'):
    t = t_axis(sec)
    if shape == 'exp':
        f = f0 * (f1 / f0) ** (t / sec)
    else:
        f = f0 + (f1 - f0) * t / sec
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def reverb_ir(sec, r, damp=3000.0, decay=3.0):
    n = int(sec * SR)
    ir = r.standard_normal(n) * np.exp(-np.arange(n) / SR * decay / sec * 2.0)
    ir = lp(ir, damp)
    ir[0] = 1.0
    return ir / np.sqrt(np.sum(ir ** 2))


def reverb(x, r, sec=1.6, mix=0.3, damp=4000.0):
    ir = reverb_ir(sec, r, damp)
    wet = signal.fftconvolve(x, ir)[:len(x)]
    return (1 - mix) * x + mix * wet


def place(buf, snd, at, gain=1.0):
    i = int(at * SR)
    if i >= len(buf):
        return
    j = min(len(buf), i + len(snd))
    buf[i:j] += snd[:j - i] * gain


def loopify(x, xfade=3.0):
    """Seamless loop: the last `xfade` seconds fade into the start."""
    n = int(xfade * SR)
    body = x[:-n].copy()
    tail = x[-n:]
    ramp = np.linspace(0, 1, n)
    body[:n] = body[:n] * ramp + tail * (1 - ramp)
    return body


def norm(x, peak_db=-1.0):
    p = np.max(np.abs(x)) + 1e-9
    return x / p * (10 ** (peak_db / 20))


def to_db(x, rms_db):
    """Scale to an RMS level (rough loudness target; beds sit below effects)."""
    rms = np.sqrt(np.mean(x ** 2)) + 1e-9
    y = x * (10 ** (rms_db / 20) / rms)
    p = np.max(np.abs(y))
    return y / p * 0.89 if p > 0.89 else y


def write(name, x, rms_db=None, peak_db=-1.0, quality=4, lufs=None):
    os.makedirs(OUT, exist_ok=True)
    x = np.asarray(x, dtype=float).copy()
    k = min(int(0.004 * SR), len(x) // 4)
    if lufs is None:   # one-shots: no click at either end
        x[:k] *= np.linspace(0, 1, k)
        f = min(int(0.03 * SR), len(x) // 4)
        x[-f:] *= np.linspace(1, 0, f)
    y = to_db(x, rms_db) if rms_db is not None else norm(x, peak_db)
    pcm = (np.clip(y, -1, 1) * 32767).astype(np.int16)
    with tempfile.TemporaryDirectory() as td:
        wav = os.path.join(td, name + '.wav')
        wavfile.write(wav, SR, pcm)
        out = os.path.join(OUT, name + '.ogg')
        af = []
        if lufs is not None:   # one linear gain to the target loudness (a dynamic normaliser would break the loop seam)
            meas = subprocess.run(['ffmpeg', '-hide_banner', '-nostats', '-i', wav, '-af', 'ebur128', '-f', 'null', '-'],
                                  capture_output=True, text=True).stderr
            got = float([l for l in meas.splitlines() if l.strip().startswith('I:')][-1].split()[1])
            af = ['-af', 'volume=%.2fdB,alimiter=limit=0.89' % (lufs - got)]
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav] + af + ['-c:a', 'libvorbis', '-q:a', str(quality), out], check=True)
    print('wrote', name, '%.1fs' % (len(x) / SR))


# --- voices ------------------------------------------------------------------------------------------------------------

def bird_call(r, kind):
    """One call of an invented songbird: a few fast pitch-swept notes (chapter 11: invent species, no Earth birds)."""
    notes = []
    base = r.uniform(2200, 4200)
    for k in range(r.integers(2, 6)):
        d = r.uniform(0.04, 0.14)
        f0 = base * r.uniform(0.8, 1.25)
        f1 = f0 * (r.uniform(1.2, 1.8) if kind % 2 == 0 else r.uniform(0.55, 0.85))
        tone = sweep(f0, f1, d) * env_ad(int(d * SR), 0.005, d, 3.0)
        tone += 0.25 * sweep(f0 * 2, f1 * 2, d) * env_ad(int(d * SR), 0.005, d * 0.6, 3.0)
        notes.append(tone)
        notes.append(np.zeros(int(r.uniform(0.03, 0.09) * SR)))
    return np.concatenate(notes)


def insect_bed(sec, r, f=6200, rate=28.0, depth=0.8):
    n = int(sec * SR)
    x = bp(white(n, r), f * 0.85, f * 1.15, 3)
    t = np.arange(n) / SR
    am = 1 - depth * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * rate * t)))
    slow = 0.6 + 0.4 * np.sin(2 * np.pi * t / r.uniform(5, 11) + r.uniform(0, 6))
    return x * am * slow


def wind_bed(sec, r, cut=500.0, gust=0.15):
    n = int(sec * SR)
    x = lp(pink(n, r), cut, 2)
    t = np.arange(n) / SR
    g = 0.55 + 0.45 * np.sin(2 * np.pi * gust * t + r.uniform(0, 6)) * np.sin(2 * np.pi * gust * 0.37 * t)
    return x * g


def water_bed(sec, r, bright=1.0):
    n = int(sec * SR)
    x = bp(white(n, r), 400, 3500 * bright, 2)
    am = lp(np.abs(white(n, r)), 18.0)
    am = am / (np.max(am) + 1e-9)
    y = x * (0.4 + am)
    # bubbles: short rising sines
    for _ in range(int(sec * 6)):
        d = r.uniform(0.01, 0.04)
        f = r.uniform(500, 1600)
        b = sweep(f, f * 1.8, d) * env_ad(int(d * SR), 0.002, d, 4)
        place(y, b, r.uniform(0, sec - 0.1), r.uniform(0.05, 0.2))
    return y


def frog(r):
    d = r.uniform(0.18, 0.35)
    n = int(d * SR)
    f = r.uniform(180, 420)
    t = np.arange(n) / SR
    pulses = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * r.uniform(18, 30) * t))
    x = (np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * 2 * f * t) + 0.3 * np.sin(2 * np.pi * 3.1 * f * t)) * pulses
    return x * adsr(n, 0.01, 0.05, 0.7, 0.05)


def clink(r, f=None, d=0.6):
    """Metallic tool tap: inharmonic partials with fast decay."""
    f = f or r.uniform(900, 2200)
    n = int(d * SR)
    t = np.arange(n) / SR
    x = np.zeros(n)
    for ratio, amp in ((1.0, 1.0), (2.76, 0.5), (5.4, 0.3), (8.93, 0.15)):
        x += amp * np.sin(2 * np.pi * f * ratio * t) * np.exp(-t * (6 + ratio * 3))
    x += 0.4 * hp(white(n, r), 2000) * np.exp(-t * 80)
    return x


def murmur_bed(sec, r, voices=7):
    """Town crowd at a distance: formant-filtered noise voices with syllable rhythm, nothing intelligible."""
    n = int(sec * SR)
    y = np.zeros(n)
    t = np.arange(n) / SR
    for v in range(voices):
        f1 = r.uniform(300, 750)
        f2 = r.uniform(1100, 2200)
        src = white(n, r)
        voice = bp(src, f1 * 0.8, f1 * 1.2) + 0.5 * bp(src, f2 * 0.85, f2 * 1.15)
        rate = r.uniform(3.0, 5.5)
        syl = np.clip(np.sin(2 * np.pi * rate * t + r.uniform(0, 6)), 0, 1) ** 2
        phrase = np.clip(lp(np.repeat(r.random(int(sec) + 2) > 0.45, SR)[:n].astype(float), 1.5), 0, 1)
        y += voice * syl * phrase * r.uniform(0.4, 1.0)
    return lp(y, 2600)


def drip(r):
    d = 1.2
    n = int(d * SR)
    f = r.uniform(900, 1700)
    t = np.arange(n) / SR
    x = np.sin(2 * np.pi * np.cumsum(f * (1 + 0.6 * np.exp(-t * 60))) / SR) * np.exp(-t * 18)
    x[:int(0.002 * SR)] *= np.linspace(0, 1, int(0.002 * SR))
    return x


def crackle_bed(sec, r):
    n = int(sec * SR)
    roar = lp(brown(n, r), 300) * 0.6 + bp(white(n, r), 200, 900) * 0.15
    y = roar.copy()
    for _ in range(int(sec * 14)):
        d = r.uniform(0.003, 0.02)
        pop = hp(white(int(d * SR), r), 1500) * env_ad(int(d * SR), 0.0005, d, 5)
        place(y, pop, r.uniform(0, sec - 0.05), r.uniform(0.3, 1.2))
    return y


def boom(r, f0=90.0, f1=32.0, d=1.6, noise=0.5):
    n = int(d * SR)
    t = np.arange(n) / SR
    body = np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * 7)) / SR) * np.exp(-t * 3.2 / d * 1.6)
    crunch = lp(white(n, r), 1800) * np.exp(-t * 14) * noise
    out = body + crunch
    f = int(0.05 * SR)
    out[-f:] *= np.linspace(1, 0, f)   # no step at the end of the body
    return out


def pluck(f, d, r, bright=0.5):
    """Karplus-Strong string: the homeland's small plucked instrument."""
    n = int(d * SR)
    p = max(int(SR / f), 2)
    buf = lp(r.uniform(-1, 1, p * 4), 2500 + 4000 * bright)[-p:]
    buf = buf / (np.max(np.abs(buf)) + 1e-9)
    out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * (0.994 + 0.004 * bright)
    out = lp(out, 3500 + 3000 * bright) * np.exp(-np.arange(n) / SR * 1.2)
    out[:int(0.003 * SR)] *= np.linspace(0, 1, int(0.003 * SR))
    f = int(0.02 * SR)
    out[-f:] *= np.linspace(1, 0, f)
    return out


def pad_chord(freqs, d, r, cut=1400.0, detune=0.004):
    n = int(d * SR)
    t = np.arange(n) / SR
    y = np.zeros(n)
    for f in freqs:
        for k in (-1, 0, 1):
            ff = f * (1 + k * detune)
            ph = r.uniform(0, 1)
            y += 2 * ((t * ff + ph) % 1.0) - 1   # saw
    y = lp(y, cut, 2)
    return y * adsr(n, d * 0.3, d * 0.2, 0.8, d * 0.35)


def note(name):
    names = {'C': -9, 'C#': -8, 'D': -7, 'D#': -6, 'E': -5, 'F': -4, 'F#': -3, 'G': -2, 'G#': -1, 'A': 0, 'A#': 1, 'B': 2}
    pitch, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((names[pitch] + (octave - 4) * 12) / 12)


# --- the library -------------------------------------------------------------------------------------------------------

def make_ui():
    r = rng(11)
    n = int(0.06 * SR)
    t = np.arange(n) / SR
    click = (np.sin(2 * np.pi * 2400 * t) * 0.4 + np.sin(2 * np.pi * 820 * t)) * np.exp(-t * 90)
    click += 0.15 * hp(white(n, r), 3000) * np.exp(-t * 300)
    write('ui_click', click, peak_db=-6)
    def two(f0, f1, name, d=0.11):
        a = np.sin(2 * np.pi * f0 * t_axis(d)) * env_ad(int(d * SR), 0.004, d, 4)
        b = np.sin(2 * np.pi * f1 * t_axis(d * 1.6)) * env_ad(int(d * 1.6 * SR), 0.004, d * 1.6, 4)
        y = np.zeros(int(d * 2.8 * SR))
        place(y, a, 0.0)
        place(y, b, d * 0.8)
        write(name, reverb(y, r, 0.6, 0.18), peak_db=-6)
    two(880, 1320, 'ui_confirm')
    two(740, 494, 'ui_cancel')
    # quest accepted: three rising plucks; quest complete: plucked chord + shimmer; reward: coin
    y = np.zeros(int(1.4 * SR))
    for i, f in enumerate((note('D5'), note('F#5'), note('A5'))):
        place(y, pluck(f, 0.9, r, 0.8), i * 0.11, 0.8)
    write('quest_accept', reverb(y, r, 1.2, 0.25), peak_db=-4)
    y = np.zeros(int(2.6 * SR))
    for i, f in enumerate((note('D4'), note('A4'), note('D5'), note('F#5'), note('A5'))):
        place(y, pluck(f, 2.0, r, 0.9), i * 0.07, 0.7)
    place(y, bp(white(int(2.0 * SR), r), 5000, 9000) * env_ad(int(2.0 * SR), 0.3, 1.5, 3) * 0.15, 0.1)
    write('quest_complete', reverb(y, r, 1.8, 0.3), peak_db=-3)
    c = np.zeros(int(0.7 * SR))
    place(c, clink(r, 2600, 0.5), 0.0, 0.7)
    place(c, clink(r, 3300, 0.5), 0.07, 0.5)
    write('reward_claim', reverb(c, r, 0.8, 0.2), peak_db=-6)


def make_combat():
    r = rng(23)
    # wind-ups: the preparatory sound before every enemy attack (rising pressure), light and heavy
    d = 0.7
    n = int(d * SR)
    t = np.arange(n) / SR
    rise = bp(white(n, r), 300, 2500) * (t / d) ** 2
    rise += 0.4 * sweep(180, 420, d) * (t / d) ** 1.5
    write('windup_light', lp(rise, 3000) * adsr(n, 0.05, 0.1, 1.0, 0.04), peak_db=-5)
    d = 1.4
    n = int(d * SR)
    t = np.arange(n) / SR
    growl = sweep(55, 110, d) * (1 + 0.5 * np.sin(2 * np.pi * 23 * t)) * (t / d) ** 1.5
    rumble = lp(brown(n, r), 220) * (t / d)
    hiss = bp(white(n, r), 800, 4000) * (t / d) ** 3 * 0.5
    write('windup_heavy', (growl * 0.8 + rumble + hiss) * adsr(n, 0.1, 0.1, 1.0, 0.05), peak_db=-3)
    # impacts: the spatial hit that follows
    imp = np.zeros(int(0.5 * SR))
    place(imp, boom(r, 160, 70, 0.35, 0.9), 0.0, 0.9)
    write('impact_light', imp, peak_db=-3)
    imp = np.zeros(int(1.4 * SR))
    place(imp, boom(r, 110, 34, 1.3, 1.1), 0.0, 1.0)
    place(imp, lp(white(int(0.6 * SR), r), 900) * env_ad(int(0.6 * SR), 0.002, 0.5, 6), 0.01, 0.5)
    write('impact_heavy', reverb(imp, r, 1.0, 0.15, 2500), peak_db=-1)
    # boss: landing thud with debris, phase change (deep swell and a hit), death (long fall and rumble)
    land = np.zeros(int(1.6 * SR))
    place(land, boom(r, 80, 30, 1.2, 0.6), 0.0)
    for _ in range(40):
        dd = r.uniform(0.01, 0.04)
        pebble = bp(white(int(dd * SR), r), 1500, 6000) * env_ad(int(dd * SR), 0.001, dd, 5)
        place(land, pebble, r.uniform(0.05, 0.9), r.uniform(0.05, 0.25))
    write('boss_land', land, peak_db=-1)
    d = 2.6
    n = int(d * SR)
    t = np.arange(n) / SR
    swell = bp(white(n, r), 2000, 9000) * (t / d) ** 3
    swell += pad_chord([note('D2'), note('A2'), note('F3')], d, r, 900) * 0.6
    ph = np.zeros(int(4.0 * SR))
    place(ph, swell, 0.0, 0.8)
    place(ph, boom(r, 120, 36, 1.4, 1.0), d - 0.05, 1.0)
    write('boss_phase', reverb(ph, r, 2.2, 0.3, 3000), peak_db=-1)
    death = np.zeros(int(5.0 * SR))
    place(death, sweep(220, 40, 2.4) * env_ad(int(2.4 * SR), 0.05, 2.4, 2.0), 0.0, 0.6)
    place(death, boom(r, 70, 24, 3.0, 0.8), 0.25, 1.0)
    place(death, lp(brown(int(4.0 * SR), r), 160) * env_ad(int(4.0 * SR), 0.4, 3.6, 3.0), 0.5, 0.8)
    write('boss_death', reverb(death, r, 2.8, 0.3, 2500), peak_db=-1)


def make_beds(sec=44.0):
    """Zone ambience beds, loopable (chapter 11 vocabulary: water, market tools, foliage, stone, distant creatures)."""
    # woodland day: wind in leaves, insects high, invented songbirds as spaced calls
    r = rng(31)
    n = int(sec * SR)
    y = wind_bed(sec, r, 900, 0.09) * 0.5 + bp(wind_bed(sec, r, 4000, 0.21), 1200, 3500) * 0.06
    y += insect_bed(sec, r, 7200, 31, 0.6) * 0.02
    y = lp(y, 6000)
    for k in range(int(sec / 3.2)):
        call = bird_call(r, k % 3)
        place(y, lp(call, 7000), r.uniform(0, sec - 1.0), r.uniform(0.04, 0.13))
    write('amb_woodland_day', loopify(reverb(y, r, 1.4, 0.2)), lufs=-30)
    # woodland night: insects, frogs, low wind
    r = rng(32)
    y = wind_bed(sec, r, 380, 0.06) * 0.4
    y += insect_bed(sec, r, 4300, 22, 0.7) * 0.12 + insect_bed(sec, r, 5600, 37, 0.85) * 0.08
    for _ in range(int(sec * 1.1)):
        place(y, frog(r), r.uniform(0, sec - 0.5), r.uniform(0.04, 0.12))
    write('amb_woodland_night', loopify(reverb(y, r, 1.6, 0.25)), lufs=-30)
    # Old Crown Ford town: the ford's water, a distant crowd, tools and a cart now and then
    r = rng(33)
    y = lp(water_bed(sec, r, 0.6), 2500) * 0.08 + murmur_bed(sec, r, 8) * 0.9 + wind_bed(sec, r, 600, 0.07) * 0.2
    for _ in range(int(sec / 2.5)):
        place(y, lp(clink(r, r.uniform(700, 1500), 0.5), 4000), r.uniform(0, sec - 0.6), r.uniform(0.05, 0.15))
    for _ in range(int(sec / 9)):
        place(y, lp(bird_call(r, 1), 6000), r.uniform(0, sec - 1), 0.05)
    write('amb_ford_town', loopify(reverb(y, r, 1.2, 0.2)), lufs=-30)
    # Lantern Uplands quarry road: open wind, stone ring of distant picks
    r = rng(34)
    y = wind_bed(sec, r, 700, 0.12) * 0.7 + hp(wind_bed(sec, r, 3000, 0.27), 1200) * 0.2
    t0 = 0.0
    while t0 < sec - 1.0:
        place(y, lp(clink(r, r.uniform(1100, 1500), 0.8), 2500), t0, r.uniform(0.04, 0.08))
        t0 += r.uniform(1.1, 2.4) if r.random() > 0.3 else r.uniform(4, 7)
    write('amb_uplands_quarry', loopify(reverb(y, r, 2.2, 0.3, 2500)), lufs=-30)
    # Lantern Depot: wind through timber, creaks, a hanging lantern chain
    r = rng(35)
    y = wind_bed(sec, r, 500, 0.1) * 0.6
    for _ in range(int(sec / 3)):
        d = r.uniform(0.3, 0.8)
        creak = bp(sweep(r.uniform(140, 260), r.uniform(120, 300), d) * (1 + 0.5 * np.sign(np.sin(2 * np.pi * 40 * t_axis(d)))), 200, 1500)
        place(y, creak * env_ad(int(d * SR), 0.05, d, 3), r.uniform(0, sec - 1), r.uniform(0.04, 0.1))
    for _ in range(int(sec / 6)):
        place(y, clink(r, r.uniform(2400, 3200), 0.4) * 0.5, r.uniform(0, sec - 0.5), 0.05)
    write('amb_depot', loopify(reverb(y, r, 1.6, 0.25)), lufs=-30)
    # caves and cisterns: drips in a big wet room, low rumble
    r = rng(36)
    y = lp(brown(n, r), 120) * 0.5 + bp(white(n, r), 150, 400) * 0.03
    for _ in range(int(sec * 0.9)):
        place(y, drip(r), r.uniform(0, sec - 1.3), r.uniform(0.05, 0.2))
    write('amb_cave', loopify(reverb(y, r, 3.5, 0.45, 2200)), lufs=-30)
    # Confluence: a broad river and wind over open water
    r = rng(37)
    y = lp(water_bed(sec, r, 1.0), 4000) * 0.35 + wind_bed(sec, r, 800, 0.08) * 0.35
    for _ in range(int(sec / 6)):
        place(y, lp(bird_call(r, 2), 5000), r.uniform(0, sec - 1), 0.04)
    write('amb_confluence', loopify(reverb(y, r, 1.4, 0.2)), lufs=-30)
    # fire spot (hearths, the MQ06 depot fires): a 3D loop
    r = rng(38)
    write('spot_fire', loopify(crackle_bed(20.0, r)), lufs=-26)


def make_music():
    """Short loopable cues: a small instrument per place (chapter 11), restrained, under speech."""
    r = rng(51)
    bpm = 72
    beat = 60 / bpm
    # home: warm plucked lullaby over a soft pad (D major)
    prog = [['D3', 'A3', 'F#4'], ['B2', 'F#3', 'D4'], ['G2', 'D3', 'B3'], ['A2', 'E3', 'C#4']]
    bars = 8
    y = np.zeros(int((bars * 4 * beat + 4) * SR))
    for b in range(bars):
        ch = prog[b % 4]
        place(y, pad_chord([note(c) for c in ch], 4 * beat + 1.0, r, 900) * 0.18, b * 4 * beat)
        arp = [note(ch[1]) * 2, note(ch[2]) * 2, note(ch[0]) * 4, note(ch[2]) * 2]
        for i in range(8):
            place(y, pluck(arp[i % 4], 1.4, r, 0.4), b * 4 * beat + i * beat / 2, 0.35 if i % 2 == 0 else 0.22)
    write('mus_home', loopify(reverb(y, r, 2.0, 0.3), 2.0), lufs=-26)
    # Ford: folk pluck tune with a walking bass (G mixolydian)
    r = rng(52)
    bpm = 96
    beat = 60 / bpm
    prog = [['G2', 'D3', 'B3'], ['F2', 'C3', 'A3'], ['C3', 'G3', 'E4'], ['G2', 'D3', 'B3']]
    mel = ['B4', 'D5', 'E5', 'D5', 'B4', 'A4', 'G4', 'A4', 'C5', 'A4', 'F4', 'A4', 'G4', 'E4', 'G4', 'C5']
    bars = 8
    y = np.zeros(int((bars * 4 * beat + 4) * SR))
    for b in range(bars):
        ch = prog[b % 4]
        for i in range(4):
            place(y, pluck(note(ch[0]) if i % 2 == 0 else note(ch[1]), 0.9, r, 0.2), b * 4 * beat + i * beat, 0.45)
        for i in range(4):
            m = mel[(b * 4 + i) % len(mel)]
            place(y, pluck(note(m), 1.2, r, 0.7), b * 4 * beat + i * beat + (beat / 2 if i % 2 else 0), 0.4)
    write('mus_ford', loopify(reverb(y, r, 1.4, 0.22), 2.0), lufs=-26)
    # Uplands: open fifths, slow, windy (A dorian)
    r = rng(53)
    y = np.zeros(int(36 * SR))
    for i, ch in enumerate([['A2', 'E3', 'B3'], ['G2', 'D3', 'A3'], ['A2', 'E3', 'C4'], ['D3', 'A3', 'E4']]):
        place(y, pad_chord([note(c) for c in ch], 9.5, r, 1100) * 0.2, i * 8.0)
        for k in range(3):
            place(y, pluck(note(ch[2]) * (2 if k else 1), 3.0, r, 0.6), i * 8.0 + 1.0 + k * 2.3, 0.25)
    write('mus_uplands', loopify(reverb(y, r, 2.6, 0.35), 3.0), lufs=-26)
    # dungeon: low drone with a slow heartbeat and sparse high tones
    r = rng(54)
    sec = 40.0
    n = int(sec * SR)
    t = np.arange(n) / SR
    drone = lp(sum(2 * ((t * f * (1 + 0.002 * k)) % 1.0) - 1 for k, f in enumerate((note('D2'), note('A2'), note('D2') * 1.003))), 400)
    drone *= 0.6 + 0.4 * np.sin(2 * np.pi * t / 13.0)
    y = drone * 0.25
    for k in range(int(sec / 1.6)):
        place(y, boom(r, 70, 40, 0.5, 0.0) * 0.3, k * 1.6)
        place(y, boom(r, 70, 40, 0.4, 0.0) * 0.18, k * 1.6 + 0.32)
    for _ in range(8):
        place(y, np.sin(2 * np.pi * note('A5') * r.choice([1, 1.189, 1.335]) * t_axis(3.0)) * env_ad(int(3.0 * SR), 0.8, 2.2, 3) * 0.06, r.uniform(0, sec - 3.2))
    write('mus_dungeon', loopify(reverb(y, r, 3.0, 0.4, 2500), 3.0), lufs=-26)
    # boss: driving pulse, taiko-like hits, tense ostinato (D minor)
    r = rng(55)
    bpm = 132
    beat = 60 / bpm
    bars = 8
    y = np.zeros(int((bars * 4 * beat + 3) * SR))
    ost = ['D3', 'D3', 'F3', 'D3', 'G3', 'D3', 'F3', 'E3']
    for b in range(bars):
        for i in range(8):
            f = note(ost[i])
            d = beat / 2 * 0.9
            tt = t_axis(d)
            saw = (2 * ((tt * f) % 1.0) - 1) * env_ad(len(tt), 0.005, d, 3)
            place(y, lp(saw, 1600) * 0.35, b * 4 * beat + i * beat / 2)
        for i in (0, 1.5, 2, 3):
            place(y, boom(r, 140, 55, 0.6, 0.7) * (0.8 if i in (0, 2) else 0.5), b * 4 * beat + i * beat)
        if b % 2 == 1:
            place(y, pad_chord([note('D4'), note('F4'), note('A4')], 4 * beat, r, 2200) * 0.12, b * 4 * beat)
    write('mus_boss', loopify(reverb(y, r, 1.6, 0.22), 1.0), lufs=-23)


if __name__ == '__main__':
    make_ui()
    make_combat()
    make_beds()
    make_music()
    print('done ->', OUT)
