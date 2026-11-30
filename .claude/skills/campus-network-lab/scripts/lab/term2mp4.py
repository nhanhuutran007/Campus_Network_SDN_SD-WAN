#!/usr/bin/env python3
"""term2mp4.py <rec.jsonl> <out.mp4> [--cmd "lenh hien o dau"] [--title "..."] [--sub "..."]

Dung video MP4 tu ban ghi terminal cua rec_term.py ([t, "doan van ban"] moi dong).
- Phat lai dung thu tu va moc thoi gian that; khoang lang > IDLE giay (luc dang do) duoc tua nhanh SPEED lan,
  goc tren luon hien dong ho thoi gian thuc va nhan "tua nhanh" de nguoi xem biet.
- Can: pip install pyte pillow imageio-ffmpeg
"""
import argparse
import json
import subprocess

import imageio_ffmpeg
import pyte
from PIL import Image, ImageDraw, ImageFont

W, H = 1920, 1080
COLS, ROWS = 128, 40
BG = (24, 26, 31)
FG = (220, 223, 228)
HEAD_BG = (36, 39, 46)
COLORS = {
    "default": FG, "black": (40, 40, 40), "red": (240, 98, 98), "green": (120, 210, 120),
    "brown": (230, 192, 100), "yellow": (240, 210, 110), "blue": (110, 160, 240),
    "magenta": (200, 130, 220), "cyan": (100, 205, 225), "white": (235, 235, 235),
}
BRIGHT = {"cyan": (130, 230, 245), "default": (255, 255, 255)}

ap = argparse.ArgumentParser()
ap.add_argument("rec")
ap.add_argument("out")
ap.add_argument("--cmd", default="bash demo_qos.sh day-du")
ap.add_argument("--prompt", default="root@eve-ng:~/loadtest# ")
ap.add_argument("--title", default="")
ap.add_argument("--sub", default="")
ap.add_argument("--fps", type=int, default=30)
ap.add_argument("--speed", type=float, default=1.0, help="tua nhanh khoang lang > 3 s (1 = thoi gian thuc)")
a = ap.parse_args()
FPS, SPEED, IDLE = a.fps, a.speed, 3.0

F = ImageFont.truetype("C:/Windows/Fonts/consola.ttf", 22)
FB = ImageFont.truetype("C:/Windows/Fonts/consolab.ttf", 22)
UI = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 26)
UIB = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 26)
T1 = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 54)
T2 = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 32)
CW = F.getlength("M")
LH = 24
HEADER = 56
X0 = int((W - CW * COLS) / 2)
Y0 = HEADER + 18

ev = [json.loads(l) for l in open(a.rec, encoding="utf-8") if l.strip()]
END = ev[-1][0]
chunks = [(t, s) for t, s in ev if s]

# --- anh xa thoi gian video -> thoi gian thuc (tua nhanh khoang lang) ---
seg = []  # (v0, r0, r1, speed)
v, r = 0.0, 0.0
for t, _ in chunks + [(END, None)]:
    g = t - r
    if g > IDLE and SPEED > 1:
        seg.append((v, r, r + IDLE, 1.0)); v += IDLE
        rest = g - IDLE
        seg.append((v, r + IDLE, t, SPEED)); v += rest / SPEED
    elif g > 0:
        seg.append((v, r, t, 1.0)); v += g
    r = t
VLEN = v


def real_at(vt):
    for v0, r0, r1, sp in seg:
        if vt < v0 + (r1 - r0) / sp:
            return r0 + (vt - v0) * sp, sp
    return END, 1.0


screen = pyte.Screen(COLS, ROWS)
screen.set_mode(pyte.modes.LNM)
stream = pyte.Stream(screen)


def render_term(extra_line=None):
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    for y in range(ROWS):
        row = screen.buffer[y]
        x = 0
        while x < COLS:
            ch = row[x]
            c = ch.data or " "
            if c != " ":
                col = (BRIGHT.get(ch.fg) if ch.bold and ch.fg in BRIGHT else None) or COLORS.get(ch.fg, FG)
                d.text((X0 + x * CW, Y0 + y * LH), c, font=FB if ch.bold else F, fill=col)
            x += 1
    if extra_line is not None:
        d.text((X0, Y0), extra_line, font=F, fill=FG)
    return im


def cursor(im, on):
    if on:
        d = ImageDraw.Draw(im)
        x, y = X0 + screen.cursor.x * CW, Y0 + screen.cursor.y * LH
        d.rectangle([x, y + 2, x + CW - 1, y + LH - 1], fill=(200, 200, 200))
    return im


def header(im, real, sp, label):
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, W, HEADER], fill=HEAD_BG)
    for i, c in enumerate([(237, 106, 94), (245, 191, 79), (98, 197, 84)]):
        d.ellipse([24 + i * 30, 19, 42 + i * 30, 37], fill=c)
    d.text((130, 12), label, font=UIB, fill=(230, 230, 230))
    m, s = divmod(int(real), 60)
    clock = "Thời gian thực  %02d:%02d" % (m, s)
    tw = d.textlength(clock, font=UIB)
    d.text((W - tw - 30, 12), clock, font=UIB, fill=(230, 230, 230))
    if sp > 1:
        badge = "▶▶ đang đo – tua nhanh x%d" % sp
        bw = d.textlength(badge, font=UI) + 28
        bx = W - tw - 60 - bw
        d.rounded_rectangle([bx, 10, bx + bw, 46], radius=8, fill=(190, 120, 40))
        d.text((bx + 14, 12), badge, font=UI, fill=(255, 255, 255))
    return im


def title_card():
    im = Image.new("RGB", (W, H), (18, 22, 30))
    d = ImageDraw.Draw(im)
    y = 360
    for txt, f, col in ((a.title, T1, (255, 255, 255)), (a.sub, T2, (180, 200, 220))):
        for line in txt.split("\\n") if txt else []:
            tw = d.textlength(line, font=f)
            d.text(((W - tw) / 2, y), line, font=f, fill=col)
            y += f.size + 26
        y += 20
    return im


ff = imageio_ffmpeg.get_ffmpeg_exe()
p = subprocess.Popen([ff, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "%dx%d" % (W, H),
                      "-r", str(FPS), "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20",
                      "-preset", "medium", "-movflags", "+faststart", a.out], stdin=subprocess.PIPE)
label = "Kiểm thử QoS/SLA theo lớp qua overlay SD-WAN  (Site 200 → Site 300)"
n = 0
if a.title:
    tc = title_card().tobytes()
    for _ in range(int(FPS * 5)):
        p.stdin.write(tc); n += 1
# go lenh
full = a.prompt + a.cmd
for k in range(int(FPS * 2.5)):
    shown = a.prompt + a.cmd[:int(len(a.cmd) * min(1.0, k / (FPS * 1.8)))]
    blink = "█" if (k < FPS * 1.8 or int(k * 2 / FPS) % 2 == 0) else ""
    p.stdin.write(header(render_term(shown + blink), 0, 1, label).tobytes()); n += 1
stream.feed(full + "\n")
ci = 0
cache_key, cache_img = None, None
total = int(VLEN * FPS) + 1
for f in range(total):
    real, sp = real_at(f / FPS)
    changed = False
    while ci < len(chunks) and chunks[ci][0] <= real:
        stream.feed(chunks[ci][1]); ci += 1; changed = True
    if changed or cache_img is None:
        cache_img = render_term()
    im = header(cursor(cache_img.copy(), int(f * 2 / FPS) % 2 == 0), real, sp, label)
    p.stdin.write(im.tobytes()); n += 1
while ci < len(chunks):
    stream.feed(chunks[ci][1]); ci += 1
base = render_term()
for k in range(FPS * 8):
    p.stdin.write(header(cursor(base.copy(), int(k * 2 / FPS) % 2 == 0), END, 1, label).tobytes()); n += 1
p.stdin.close()
p.wait()
print("xong: %s, %d khung hinh, %.1f giay (ban ghi that %.1f giay)" % (a.out, n, n / FPS, END))
