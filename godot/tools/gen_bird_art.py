#!/usr/bin/env python3
"""Gambar burung liar: pipit, kepodang, cekakak, kuntul, dan merpati alun-alun.

Hasil: assets/art/nature/wild_birds.png, kotak 16x18 menghadap kanan, kaki di dasar kotak.
  kolom: diam, lompat, mematuk, sayap atas, sayap tengah, sayap bawah
  baris: pipit, kepodang, cekakak, kuntul, merpati, bayangan (kecil, besar)

Jalankan dari folder godot/: python3 tools/gen_bird_art.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets/art/nature/wild_birds.png"
CELL = (16, 18)
FRAMES = ("idle", "hop", "peck", "up", "mid", "down")
# small bird, facing right; 1=dark outline b=body d=body dark w=wing t=wing tip u=belly k=beak e=eye c=cap
SM={
'idle':["............",
        "......111...",
        ".....1cce1..",
        ".....1cbbkk.",
        "..1111bbu1..",
        ".1wwwwbuu1..",
        "1ttwwbuuu1..",
        ".11.1uuu1...",
        ".....l.l...."],
'hop': ["......111...",
        ".....1cce1..",
        ".....1cbbkk.",
        "..1111bbu1..",
        ".1wwwwbuu1..",
        "1ttwwbuuu1..",
        ".11.1uuu1...",
        ".....l.l....",
        "............"],
'peck':["............",
        "............",
        ".11.........",
        "1tw1111.....",
        ".1wwwwb111..",
        "..1wwbbcc1..",
        "..1uuubcbe1.",
        "...1uuu1bk1.",
        "....l.l..k.."],
'up':  ["..11........",
        "..1t1.......",
        "..1tw1.111..",
        "...1ww1cce1.",
        ".111wwbcbbkk",
        "1ttbbbbbu1..",
        ".111uuuu1...",
        "....1111....",
        "............"],
'mid': ["............",
        "............",
        ".......111..",
        ".11111.1ce1.",
        "1ttwwwwbbbkk",
        ".1ttwwbbu1..",
        "..11uuuu1...",
        "....1111....",
        "............"],
'down':["............",
        "............",
        ".......111..",
        "......1cce1.",
        ".1111bbcbbkk",
        "1ttbwwbbu1..",
        ".111wwuu1...",
        "...1tw11....",
        "...1t1......"],
}
BG={ # kuntul / egret
'idle':["..........111..",
        ".........1bbe1.",
        ".........1bbkkk",
        ".........1b1...",
        "........1bd1...",
        "........1b1....",
        "........1bb1...",
        "....11111bb1...",
        "..11wwwwbbb1...",
        ".1wwwwwbbbd1...",
        "1twwwwbbbd1....",
        ".11dddddd1.....",
        "...111111......",
        "......l.l......",
        "......l.l......",
        "......l.l......",
        "......ll.ll...."],
'peck':["...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "....1111.......",
        "..11wwww1111...",
        ".1wwwwwbbbbb1..",
        "1twwwwbbbd1bb1.",
        ".11ddddd1..1b1.",
        "...11111..1bbe1",
        "......l.l.1bkk.",
        "......l.l..1k..",
        "......l.l...k..",
        "......l.l......",
        "......ll.ll...."],
'up':  ["...............",
        "...111.........",
        "...1tw1........",
        "...1tww1.......",
        "....1www1......",
        "....1wwww1.11..",
        ".....1wwwb1be1.",
        "....1bwwbbbbkkk",
        "lll1bbbbbbd11..",
        "llll1dddd11....",
        "....1111.......",
        "...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "..............."],
'mid': ["...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "..........11...",
        ".111111..1be1..",
        "1ttwwwwwbbbbkkk",
        "llttwwwwbbd11..",
        "lll1bddd111....",
        "....1111.......",
        "...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "..............."],
'down':["...............",
        "...............",
        "...............",
        "...............",
        "...............",
        "..........11...",
        "....111.11be1..",
        "lll1bbbbbbbbkkk",
        "llll1bwwwbd11..",
        "....1wwww11....",
        "....1www1......",
        "...1www1.......",
        "...1tw1........",
        "...1t1.........",
        "....1..........",
        "...............",
        "..............."]}
h=lambda s:tuple(int(s[i:i+2],16) for i in(0,2,4))
P={'pipit':dict(b='b98656',d='966740',w='8a5a38',t='5d3b2a',u='ecd9b4',k='e0a040',c='8c4f30',l='a8683c'),
 'kepodang':dict(b='f6c83e',d='d99a28',w='e0a52c',t='3c3440',u='ffe484',k='e8746a',c='f6c83e',l='6c5a5c'),
 'cekakak':dict(b='3f9fd0',d='2c74a8',w='2f7fb8',t='245485',u='f6efe0',k='e0663c',c='2f86c0',l='d0603c'),
 'merpati':dict(b='a4adbe',d='7c869a',w='7e899e',t='4d586c',u='c6cddb',k='e0a860',c='58908a',l='c8685c'),
 'kuntul':dict(b='fbfaf2',d='c3cfd8',w='e9eef0',t='b0c0cc',u='ffffff',k='eeb040',c='fbfaf2',l='4c4a54')}
OL={'pipit':'40291f','kepodang':'4a3420','cekakak':'1d3354','merpati':'2e3444','kuntul':'6c7a8c'}
ORDER = ("pipit", "kepodang", "cekakak", "kuntul", "merpati")


def sprite(species, frame):
    rows = BG.get(frame, BG["idle"]) if species == "kuntul" else SM[frame]
    im = Image.new("RGBA", CELL)
    ox, oy = (CELL[0] - len(rows[0])) // 2, CELL[1] - len(rows)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch == ".":
                continue
            col = OL[species] if ch == "1" else "241c28" if ch == "e" else P[species][ch]
            im.putpixel((x + ox, y + oy), h(col) + (255,))
    return im


def main():
    sheet = Image.new("RGBA", (CELL[0] * len(FRAMES), CELL[1] * (len(ORDER) + 1)))
    for r, species in enumerate(ORDER):
        for c, frame in enumerate(FRAMES):
            sheet.paste(sprite(species, frame), (c * CELL[0], r * CELL[1]))
    draw = ImageDraw.Draw(sheet)
    base = CELL[1] * len(ORDER) + CELL[1]
    for c, half in enumerate((4, 6)):
        mid = c * CELL[0] + 8
        draw.ellipse((mid - half, base - 3, mid + half - 1, base - 1), fill=(20, 24, 40, 255))
    sheet.save(OUT)


if __name__ == "__main__":
    main()
