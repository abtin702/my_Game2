from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "assets"
DEFS = """<defs>
<linearGradient id="concrete" x2=".8" y2="1"><stop stop-color="#dfd5bb"/><stop offset="1" stop-color="#879c98"/></linearGradient>
<linearGradient id="glass" x2=".9" y2="1"><stop stop-color="#9bc5bd"/><stop offset=".48" stop-color="#527e87"/><stop offset="1" stop-color="#294f62"/></linearGradient>
<linearGradient id="brick" x2=".6" y2="1"><stop stop-color="#c88a67"/><stop offset="1" stop-color="#775b53"/></linearGradient>
</defs>"""

def save(name, width, height, parts):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">{DEFS}{"".join(parts)}</svg>'
    (ASSETS / name).write_text(svg, encoding="utf-8")

def rect(x, y, w, h, color, extra=""):
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{color}" {extra}/>'

def window(x, y, w, h, lit=False):
    return (rect(x-2, y-2, w+4, h+4, "#526b70") +
            rect(x, y, w, h, "#d5b77c" if lit else "url(#glass)") +
            rect(x+3, y+3, w*.28, 2, "#c2d5c6") +
            rect(x+w/2, y, 2, h, "#687e7d"))

p = ['<path d="M24 386 L270 386 304 369 304 68 270 82 24 82Z" fill="#728985"/>',
     rect(24, 82, 246, 303, "url(#concrete)"),
     rect(17, 74, 260, 12, "#647d7e"),
     rect(35, 54, 220, 20, "#a9b5a6"),
     rect(48, 42, 72, 12, "#647c7a")]
for row in range(5):
    y = 98 + row*49
    for col in range(5):
        x = 35 + col*46
        p.append(window(x, y, 30, 31, (row*7+col*3)%11 < 3))
        p.append(rect(x-3, y+33, 36, 3, "#748884"))
    p.append(rect(24, y+40, 246, 3, "#9aa99b"))
p += [rect(24, 346, 246, 39, "#a5b1a1"), window(43, 351, 53, 26),
      window(193, 351, 53, 26), rect(125, 344, 39, 41, "#466c75"),
      rect(121, 340, 47, 5, "#647d7e")]
save("city_apartments.svg", 320, 400, p)

p = ['<path d="M33 394 L248 394 302 369 302 71 248 43 33 65Z" fill="#506e75"/>',
     '<path d="M33 65 L248 43 248 394 33 394Z" fill="url(#glass)"/>',
     '<path d="M29 60 L247 34 306 62 302 74 247 47 33 73Z" fill="#9caeaa"/>']
for row in range(8):
    y = 83 + row*38
    p.append(rect(33, y, 215, 3, "#9bb1aa"))
    for col in range(6):
        x = 38 + col*35
        if (row*13+col*7)%17 < 3:
            p.append(rect(x, y+5, 28, 24, "#c3ae7e"))
        p.append(rect(x+30, y+3, 2, 35, "#799491"))
for row in range(8):
    p.append(f'<path d="M248 {65+row*39} L302 {88+row*35}" stroke="#78908e" stroke-width="3"/>')
p += [rect(33, 372, 215, 23, "#718782"), rect(116, 354, 53, 40, "#344f5b"),
      rect(111, 350, 64, 5, "#a7b6ac")]
save("city_offices.svg", 320, 410, p)

p = ['<path d="M18 275 L285 275 332 252 332 132 285 112 18 112Z" fill="#9d8270"/>',
     rect(18, 110, 267, 165, "url(#brick)"),
     '<path d="M8 112 L54 61 264 61 297 112Z" fill="#4d6c6d"/>',
     '<path d="M264 61 L319 88 340 132 297 112Z" fill="#405e65"/>',
     rect(13, 110, 284, 10, "#667e79")]
for row in range(4):
    for col in range(8):
        p.append(rect(24+col*32+(row%2)*8, 126+row*12, 21, 2, "#9e705d"))
for col in range(4):
    p.append(window(32+col*64, 184, 48, 51, col%2 == 0))
p += [rect(16, 164, 273, 12, "#d1b588"),
      '<path d="M20 175 H286 L295 190 H12Z" fill="#697e72"/>']
for col in range(9):
    p.append(rect(21+col*30, 175, 15, 13, "#a3ad8b"))
p += [rect(18, 255, 267, 20, "#826b5b"), rect(124, 222, 42, 52, "#526b69")]
save("city_market.svg", 350, 290, p)

people = []
for i, (coat, skin, pants) in enumerate([
        ("#547a82", "#c79c77", "#354f5b"),
        ("#a57459", "#b58e75", "#455965"),
        ("#758365", "#d0ad88", "#384f58")]):
    for frame in range(2):
        people.append(f'<g transform="translate({(i*2+frame)*60} 0)">')
        legs = ("M21 62 L14 88 9 92 22 92 31 69 40 88 49 92 53 89 43 62Z"
                if frame == 0 else
                "M21 62 L25 88 17 92 30 92 32 69 34 88 42 92 48 90 43 62Z")
        people += [f'<ellipse cx="30" cy="94" rx="21" ry="4" fill="#283f49" opacity=".3"/>',
            f'<path d="{legs}" fill="{pants}"/>',
            f'<path d="M19 31 Q30 26 41 34 L44 65 Q30 71 17 64Z" fill="{coat}" stroke="#405966" stroke-width="2"/>',
            f'<path d="M20 35 L{10+frame*6} 55 15 65 M40 36 L{51-frame*7} 55 52 59" fill="none" stroke="{coat}" stroke-width="7" stroke-linecap="round"/>',
            f'<ellipse cx="30" cy="19" rx="11" ry="14" fill="{skin}"/>',
            '<path d="M19 19 Q15 3 30 3 Q44 4 41 18 L36 11 22 14Z" fill="#354a51"/>',
            '</g>']
save("city_people.svg", 360, 100, people)
