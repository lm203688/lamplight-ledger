#!/usr/bin/env python3
"""Deterministic icon and procedural audio for The Lamplight Ledger."""
import math
import os
import random
import wave

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
AUDIO = os.path.join(ASSETS, "audio")
os.makedirs(AUDIO, exist_ok=True)
SERIF_BOLD = os.path.join(ASSETS, "fonts", "DejaVuSerif-Bold.ttf")


def make_icon():
    rng = random.Random(1218)
    S = 1024
    yy, xx = np.mgrid[0:S, 0:S]
    t = yy / float(S)
    arr = np.zeros((S, S, 3), dtype=np.float32)
    arr[:, :, 0] = 8 + 18 * t
    arr[:, :, 1] = 18 + 30 * t
    arr[:, :, 2] = 24 + 34 * t

    def glow(cx, cy, radius, color, strength):
        d = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)
        a = np.clip(1.0 - d / radius, 0, 1) ** 2 * strength
        for i in range(3):
            arr[:, :, i] += (color[i] - arr[:, :, i]) * a

    glow(512, 500, 760, (48, 112, 116), 0.55)
    glow(300, 320, 420, (244, 170, 78), 0.30)
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")

    # Mist and faint lighthouse silhouette.
    for i in range(16):
        y = 560 + i * 20
        d.line([(0, y), (S, y + rng.randrange(-8, 8))], fill=(140, 196, 196, 12), width=6)
    d.polygon([(760, 780), (800, 370), (880, 370), (920, 780)], fill=(8, 17, 22, 210))
    d.rectangle([770, 330, 910, 380], fill=(8, 17, 22, 230))
    d.polygon([(750, 330), (840, 260), (930, 330)], fill=(8, 17, 22, 230))
    d.ellipse([812, 292, 868, 350], fill=(250, 200, 112, 230))
    for r, a in [(160, 26), (280, 16), (400, 10)]:
        d.ellipse([840 - r, 321 - r * 0.45, 840 + r, 321 + r * 0.45], outline=(255, 206, 120, a), width=10)
    d.polygon([(840, 321), (1024, 160), (1024, 480)], fill=(255, 198, 110, 22))

    # Brass ring.
    cx, cy, R = 490, 520, 330
    d.ellipse([cx - R - 28, cy - R - 28, cx + R + 28, cy + R + 28], fill=(0, 0, 0, 120))
    d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(34, 26, 16, 180), outline=(188, 144, 76, 255), width=34)
    d.ellipse([cx - R + 24, cy - R + 24, cx + R - 24, cy + R - 24], outline=(246, 206, 132, 150), width=10)

    # Letter / envelope tilted.
    env = Image.new("RGBA", (560, 390), (0, 0, 0, 0))
    ed = ImageDraw.Draw(env, "RGBA")
    ed.rounded_rectangle([6, 6, 554, 384], 18, fill=(226, 211, 180, 255), outline=(142, 118, 82, 255), width=7)
    for i in range(14):
        x = 36 + i * 36
        ed.line([(x, 34), (x + 16, 356)], fill=(168, 142, 102, 26), width=3)
    for row in range(5):
        y = 70 + row * 52
        ed.line([(64, y), (496 - row * 34, y + 4)], fill=(52, 38, 25, 105), width=6)
    ed.polygon([(6, 6), (280, 208), (554, 6)], outline=(142, 118, 82, 255), width=7)
    ed.line([(6, 6), (280, 208)], fill=(142, 118, 82, 255), width=8)
    ed.line([(554, 6), (280, 208)], fill=(142, 118, 82, 255), width=8)
    ed.line([(6, 384), (262, 214)], fill=(142, 118, 82, 255), width=7)
    ed.line([(554, 384), (298, 214)], fill=(142, 118, 82, 255), width=7)
    # Wax seal.
    ed.ellipse([212, 152, 352, 292], fill=(90, 18, 16, 255))
    ed.ellipse([224, 164, 340, 280], fill=(166, 42, 32, 255))
    ed.ellipse([244, 184, 320, 260], outline=(248, 198, 132, 170), width=8)
    try:
        font = ImageFont.truetype(SERIF_BOLD, 76)
        bbox = ed.textbbox((0, 0), "L", font=font)
        ed.text((282 - (bbox[2] - bbox[0]) / 2 - bbox[0], 222 - (bbox[3] - bbox[1]) / 2 - bbox[1]),
                "L", font=font, fill=(250, 214, 150, 235))
    except Exception:
        pass
    env = env.rotate(-7, resample=Image.BICUBIC, expand=True)
    img.alpha_composite(env, (490 - env.width // 2, 530 - env.height // 2))

    # Key crossing lower right.
    kd = ImageDraw.Draw(img, "RGBA")
    kx, ky = 650, 710
    kd.ellipse([kx - 70, ky - 70, kx + 70, ky + 70], outline=(238, 204, 132, 255), width=26)
    kd.ellipse([kx - 34, ky - 34, kx + 34, ky + 34], fill=(22, 32, 34, 255))
    kd.line([(kx + 46, ky + 48), (kx + 210, ky + 212)], fill=(244, 214, 146, 255), width=30)
    kd.line([(kx + 166, ky + 170), (kx + 166, ky + 226)], fill=(214, 176, 104, 255), width=26)
    kd.line([(kx + 204, ky + 208), (kx + 204, ky + 256)], fill=(214, 176, 104, 255), width=26)

    # Lantern flame upper left.
    fx, fy = 260, 260
    for rr, aa in [(150, 30), (100, 50), (62, 82)]:
        kd.ellipse([fx - rr, fy - rr, fx + rr, fy + rr], fill=(255, 185, 92, aa))
    kd.polygon([(fx, fy - 78), (fx + 46, fy - 8), (fx + 38, fy + 50), (fx, fy + 82), (fx - 38, fy + 50), (fx - 46, fy - 8)], fill=(255, 186, 80, 255))
    kd.ellipse([fx - 22, fy + 6, fx + 22, fy + 62], fill=(255, 240, 190, 240))

    # Vignette.
    vig = Image.new("L", (S, S), 0)
    vd = ImageDraw.Draw(vig)
    vd.ellipse([-260, -260, S + 260, S + 260], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(120))
    black = Image.new("RGBA", (S, S), (4, 7, 9, 255))
    img = Image.composite(img, black, vig)
    img = img.filter(ImageFilter.UnsharpMask(radius=2, percent=80, threshold=3))
    img.convert("RGB").save(os.path.join(ASSETS, "icon.png"))
    img.convert("RGB").resize((512, 512), Image.LANCZOS).save(os.path.join(ASSETS, "icon_512.png"))
    print("icon written")


SR = 22050


def save_wav(name, samples):
    samples = np.clip(samples, -1.0, 1.0)
    data = (samples * 32767.0).astype(np.int16)
    path = os.path.join(AUDIO, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("wav", name, round(len(data) / SR, 2))


def noise(n, seed=1):
    return np.random.default_rng(seed).normal(0.0, 1.0, n)


def lowpass(sig, alpha=0.08):
    out = np.zeros_like(sig)
    acc = 0.0
    for i in range(len(sig)):
        acc += alpha * (sig[i] - acc)
        out[i] = acc
    return out


def make_audio():
    # Seamless 8-second harbor drone with slow swell.
    dur = 8.0
    n = int(SR * dur)
    t = np.arange(n) / SR
    drone = (0.16 * np.sin(2 * math.pi * 55.0 * t)
             + 0.07 * np.sin(2 * math.pi * 82.5 * t + 0.5)
             + 0.04 * np.sin(2 * math.pi * 110.0 * t + 1.2)
             + 0.025 * np.sin(2 * math.pi * 165.0 * t + 2.1))
    drone *= 0.80 + 0.20 * np.sin(2 * math.pi * 0.125 * t)
    drone += 0.02 * np.sin(2 * math.pi * 27.5 * t)
    save_wav("harbor_drone.wav", drone)

    # paper: soft paper tap 0.16s
    n = int(SR * 0.16)
    t = np.arange(n) / SR
    sig = 0.13 * lowpass(noise(n, 7), 0.28) * np.exp(-t * 26.0)
    sig += 0.05 * np.sin(2 * math.pi * 190 * t) * np.exp(-t * 32.0)
    save_wav("paper.wav", sig)

    # merge: warm two-note chime 0.34s
    n = int(SR * 0.34)
    t = np.arange(n) / SR
    sig = 0.15 * np.sin(2 * math.pi * 523.25 * t) * np.exp(-t * 11.0)
    sig += 0.10 * np.sin(2 * math.pi * 783.99 * t) * np.exp(-t * 9.0) * np.clip((t - 0.06) * 40, 0, 1)
    save_wav("merge.wav", sig)

    # stamp: approval thump 0.26s
    n = int(SR * 0.26)
    t = np.arange(n) / SR
    sig = 0.22 * np.sin(2 * math.pi * (90 - 28 * t) * t) * np.exp(-t * 22.0)
    sig += 0.10 * lowpass(noise(n, 19), 0.12) * np.exp(-t * 18.0)
    save_wav("stamp.wav", sig)

    # turn: page swish 0.30s
    n = int(SR * 0.30)
    t = np.arange(n) / SR
    env = np.clip(t / 0.05, 0, 1) * np.exp(-t * 9.0)
    sig = 0.12 * lowpass(noise(n, 31), 0.35) * env
    sig += 0.05 * np.sin(2 * math.pi * 320 * t) * np.exp(-t * 14.0)
    save_wav("turn.wav", sig)

    # click: quiet woody tap 0.10s
    n = int(SR * 0.10)
    t = np.arange(n) / SR
    sig = 0.10 * np.sin(2 * math.pi * 760 * t) * np.exp(-t * 58.0)
    save_wav("click.wav", sig)

    # chime: rising arpeggio 0.70s
    n = int(SR * 0.70)
    t = np.arange(n) / SR
    sig = np.zeros(n)
    for idx, f in enumerate([392.0, 523.25, 659.25, 783.99]):
        st = int(idx * 0.075 * SR)
        tt = np.arange(n - st) / SR
        sig[st:] += (0.11 - idx * 0.012) * np.sin(2 * math.pi * f * tt) * np.exp(-tt * 7.5)
    save_wav("chime.wav", sig)

    # seal: wax press + low chime 0.38s
    n = int(SR * 0.38)
    t = np.arange(n) / SR
    sig = 0.16 * np.sin(2 * math.pi * (120 - 35 * t) * t) * np.exp(-t * 20.0)
    sig += 0.07 * np.sin(2 * math.pi * 392 * t) * np.exp(-t * 8.0)
    save_wav("seal.wav", sig)


if __name__ == "__main__":
    make_icon()
    make_audio()