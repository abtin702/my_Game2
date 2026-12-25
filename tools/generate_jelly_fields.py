from pathlib import Path
import random

out = Path(__file__).resolve().parents[1] / "assets"
rng = random.Random(705)

def save(name, w, h, content):
    (out / name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{content}</svg>', encoding="utf-8")

defs = """<defs>
<linearGradient id="sky" x2="0" y2="1"><stop stop-color="#215879"/><stop offset="1" stop-color="#80c4b5"/></linearGradient>
<linearGradient id="hill" x2=".2" y2="1"><stop stop-color="#91bd83"/><stop offset="1" stop-color="#508f74"/></linearGradient>
<linearGradient id="ground" x2=".1" y2="1"><stop stop-color="#73ad82"/><stop offset="1" stop-color="#43876f"/></linearGradient>
<linearGradient id="petal" x2=".2" y2="1"><stop stop-color="#f3b4cf"/><stop offset="1" stop-color="#ae77b0"/></linearGradient>
</defs>"""

def flower(x, y, s, color):
    p = [f'<g transform="translate({x} {y}) scale({s})">',
         '<path d="M0 0 Q-8 -21 0 -43 M-2 -13 Q-15 -28 -21 -24 M-4 -20 Q8 -30 16 -27" fill="none" stroke="#548765" stroke-width="4" stroke-linecap="round"/>']
    for angle in range(0, 360, 60):
        p.append(f'<g transform="rotate({angle} 0 -42)"><ellipse cx="0" cy="-51" rx="8" ry="15" fill="{color}" stroke="#a57eaa" stroke-width="1.2"/><path d="M0 -47 Q-4 -54 0 -60" fill="none" stroke="#f4c9de" stroke-width="1.5" opacity=".7"/></g>')
    p.append('<circle cy="-42" r="7" fill="#e1bd70"/></g>')
    return "".join(p)

p = [defs, '<rect width="960" height="540" fill="url(#sky)"/>']
for x in range(-60, 1000, 160):
    p.append(f'<path d="M{x} 0 h35 l130 260 h-70Z" fill="#d4ead0" opacity=".09"/>')
for _ in range(65):
    x, y, r = rng.randrange(960), rng.randrange(8, 145), rng.randrange(2, 6)
    p.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="none" stroke="#c2e5d6" opacity=".32" stroke-width="1.5"/>')
p += ['<path d="M0 151 Q72 62 175 117 T365 113 Q440 68 526 122 T721 109 Q836 67 960 121 V260 H0Z" fill="#568e87"/>',
      '<path d="M0 161 Q85 89 184 144 T390 131 Q467 94 559 143 T755 128 Q874 88 960 145 V300 H0Z" fill="url(#hill)"/>',
      '<path d="M0 199 Q115 135 238 174 T479 169 Q598 135 722 178 T960 165 V540 H0Z" fill="url(#ground)"/>']
p += ['<g fill="none" stroke="#a6c590" stroke-width="2" opacity=".4"><path d="M2 162 Q75 111 157 136 M225 148 Q304 120 365 136 M564 149 Q629 128 700 142 M762 143 Q852 110 939 136"/></g>',
      '<g fill="none" stroke="#477c70" stroke-width="3" opacity=".35"><path d="M4 197 Q96 160 191 175 M269 180 Q345 160 427 177 M718 184 Q818 159 936 180"/></g>']
for x in range(18, 950, 42):
    p.append(flower(x, 183 + int(8*((x*11)%13)/13), .22 + rng.random()*.22, "#ce99bd"))
for i in range(180):
    x, y = rng.randrange(960), rng.randrange(190, 540)
    p.append(f'<path d="M{x} {y} q5 -3 11 0" fill="none" stroke="#91b488" opacity=".28" stroke-width="2"/>')
for x in range(10, 960, 27):
    y = 164 + int(13 * ((x*7)%17)/17)
    p.append(flower(x, y, .14 + rng.random()*.16, "#c8a4c4"))
save("jelly_fields.svg", 960, 540, "".join(p))

p = [defs]
for i in range(3):
    p.append(f'<g transform="translate({i*160} 0)">')
    if i == 0:
        p.append('<ellipse cx="80" cy="147" rx="71" ry="10" fill="#315f50" opacity=".4"/>')
        for x, y, s in [(36, 144, .9), (85, 145, 1.8), (125, 143, 1.1)]:
            p.append(flower(x, y, s, "#d5a0ca"))
    elif i == 1:
        p.append('<ellipse cx="80" cy="148" rx="72" ry="10" fill="#315f50" opacity=".4"/>')
        p.append('<path d="M10 144 Q16 106 48 100 L65 74 105 85 120 107 Q145 106 151 145Z" fill="#778e7b" stroke="#54796b" stroke-width="4"/>')
        p.append('<path d="M25 121 Q53 101 77 103 L104 92" fill="none" stroke="#a9b69a" stroke-width="5"/>')
        p.append(flower(119, 144, 1.05, "#c592b5"))
    else:
        p.append('<ellipse cx="80" cy="148" rx="70" ry="10" fill="#315f50" opacity=".4"/>')
        p.append('<g fill="none" stroke="#79a77e" stroke-width="9" stroke-linecap="round"><path d="M70 145 Q41 110 50 52 M75 145 Q68 97 82 25 M84 145 Q112 106 113 55 M97 143 Q135 117 138 88"/></g>')
        p.append('<g fill="#b5bd88"><circle cx="50" cy="52" r="7"/><circle cx="82" cy="25" r="8"/><circle cx="113" cy="55" r="7"/></g>')
    p.append('</g>')
save("jelly_plants.svg", 480, 160, "".join(p))
