from pathlib import Path
import random

out = Path(__file__).resolve().parents[1] / "assets"
rng = random.Random(1999)

def save(name, w, h, parts):
    (out / name).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{"".join(parts)}</svg>', encoding="utf-8")

defs = """<defs>
<linearGradient id="wall" x2=".2" y2="1"><stop stop-color="#773e37"/><stop offset="1" stop-color="#b66d50"/></linearGradient>
<linearGradient id="floor" x2="0" y2="1"><stop stop-color="#b19d78"/><stop offset="1" stop-color="#786f58"/></linearGradient>
<linearGradient id="seat" x2=".3" y2="1"><stop stop-color="#dd8063"/><stop offset="1" stop-color="#8f4039"/></linearGradient>
<linearGradient id="wood" x2=".3" y2="1"><stop stop-color="#e0b67c"/><stop offset="1" stop-color="#916348"/></linearGradient>
<linearGradient id="glass" x2=".8" y2="1"><stop stop-color="#8ebeb8"/><stop offset="1" stop-color="#376475"/></linearGradient>
</defs>"""

p = [defs, '<rect width="960" height="540" fill="url(#wall)"/>',
     '<path d="M0 0 L480 120 960 0Z" fill="#624038"/>',
     '<path d="M0 205 L480 160 960 205 V540 H0Z" fill="url(#floor)"/>']
for side in [-1, 1]:
    for i in range(10):
        x = 480+side*(45+i*53)
        p.append(f'<path d="M{x} 0 L480 120" stroke="#8c5c46" stroke-width="4"/>')
    for i in range(7):
        x = 480+side*(70+i*73)
        p.append(f'<path d="M{x} 10 L{x} {160+abs(x-480)*.10}" stroke="#804838" stroke-width="5"/>')
    for i in range(4):
        x = 480+side*(100+i*112)
        y = 132+abs(x-480)*.07
        p.append(f'<ellipse cx="{x}" cy="{y}" rx="{10+i*3}" ry="{12+i*3}" fill="#694d41" stroke="#d3a577" stroke-width="5"/>')
        p.append(f'<ellipse cx="{x}" cy="{y}" rx="{6+i*3}" ry="{8+i*3}" fill="url(#glass)"/>')
    for i in range(4):
        x = 480+side*(75+i*125)
        y = 22+abs(x-480)*.12
        p.append(f'<path d="M{x} 0 V{y}" stroke="#4f3d37" stroke-width="3"/><path d="M{x-16} {y+8} Q{x} {y-16} {x+16} {y+8}Z" fill="#d2a166" stroke="#775342" stroke-width="3"/><ellipse cx="{x}" cy="{y+9}" rx="16" ry="4" fill="#f3d394"/>')
p.append('<path d="M0 196 L480 157 960 196" fill="none" stroke="#754837" stroke-width="12"/>')
p.append('<path d="M0 207 L480 166 960 207" fill="none" stroke="#d09868" stroke-width="4"/>')
for side in [-1, 1]:
    edge = 0 if side == -1 else 960
    p.append(f'<path d="M{edge} 0 L480 120 480 166 {edge} 370Z" fill="url(#wall)" stroke="#754637" stroke-width="4"/>')
    p.append(f'<path d="M{edge} 285 L480 151 480 166 {edge} 370Z" fill="#754738"/>')
    for level in range(6):
        y = 30 + level*45
        p.append(f'<path d="M{edge} {y} L480 {122+level*7}" fill="none" stroke="#744536" stroke-width="3" opacity=".8"/>')
    for dist in [440, 335, 248, 177, 120, 76, 43]:
        x = 480+side*dist
        y = 140 + dist*.24
        rx, ry = 4+dist*.035, 7+dist*.052
        if dist == 440:
            p.append(f'<path d="M{x-28} {y-34} l56 9 v64 l-56 -8Z" fill="#79513b" stroke="#d3a66d" stroke-width="4"/>')
            p.append(f'<path d="M{x-21} {y-26} l42 7 v47 l-42 -6Z" fill="#729994"/>')
            p.append(f'<path d="M{x-14} {y+1} q12 -18 25 -2 l8 -7 v16 l-9 -6 q-13 12 -24 -1Z" fill="#d3ac74"/>')
            continue
        p.append(f'<ellipse cx="{x}" cy="{y}" rx="{rx+5}" ry="{ry+5}" fill="#79513d" stroke="#c89b68" stroke-width="3"/>')
        p.append(f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="url(#glass)" stroke="#526b69" stroke-width="2"/>')
        p.append(f'<path d="M{x-rx*.65} {y-ry*.25} l{rx*.65} {-ry*.5}" stroke="#c4d2b7" stroke-width="2" opacity=".6"/>')
    p.append(f'<path d="M{edge} 355 L480 164" stroke="#c39565" stroke-width="7"/>')
save("service_room.svg", 960, 540, p)

p = [defs,
     '<ellipse cx="145" cy="171" rx="131" ry="19" fill="#3c4239" opacity=".3"/>',
     '<path d="M20 111 V65 Q20 42 39 42 H245 Q265 42 268 65 V120Z" fill="url(#seat)" stroke="#783f36" stroke-width="5"/>',
     '<path d="M39 59 H242 M58 50 V110 M108 50 V110 M158 50 V110 M208 50 V110" stroke="#a74e42" stroke-width="4"/>',
     '<path d="M17 113 Q142 94 273 111 L267 134 Q144 151 20 133Z" fill="url(#seat)" stroke="#783f36" stroke-width="4"/>',
     '<path d="M102 129 H177 L171 169 H108Z" fill="#795641"/>',
     '<path d="M60 106 Q142 87 224 106 L235 117 Q146 138 48 118Z" fill="url(#wood)" stroke="#795642" stroke-width="4"/>']
save("service_booth.svg", 290, 190, p)

colors = ["#6eaaa2", "#b58c69", "#839fc1", "#ba7e81", "#91a566", "#9d8caf", "#70a9b5", "#c89c72", "#8caa88", "#b68467"]
p = [defs]
for i, color in enumerate(colors):
    x, y = (i%5)*170, (i//5)*190
    p.append(f'<g transform="translate({x} {y})">')
    p += ['<ellipse cx="85" cy="177" rx="70" ry="9" fill="#3a4039" opacity=".35"/>',
          '<path d="M23 127 V65 Q23 48 39 48 H132 Q148 48 148 66 V131Z" fill="url(#seat)" stroke="#783f36" stroke-width="4"/>',
          '<path d="M52 91 Q81 76 113 92 L127 139 H40Z" fill="#688288" stroke="#48656b" stroke-width="3"/>',
          f'<path d="M47 64 L29 45 32 78 49 83 M123 62 L141 43 139 77 122 82" fill="{color}" stroke="#586b68" stroke-width="3"/>',
          f'<path d="M44 69 Q43 36 81 30 Q115 30 126 60 Q136 72 126 90 Q113 110 77 106 Q45 99 44 69Z" fill="{color}" stroke="#586b68" stroke-width="4"/>']
    if i%3 == 0:
        p.append('<path d="M52 43 Q74 15 107 34 L116 45Z" fill="#745e50" stroke="#554c43" stroke-width="3"/>')
    elif i%3 == 1:
        p.append(f'<path d="M66 35 L77 15 91 33 104 17 111 42Z" fill="{color}" stroke="#586b68" stroke-width="3"/>')
    p += ['<ellipse cx="69" cy="63" rx="14" ry="17" fill="#eee8d2" stroke="#627470" stroke-width="3"/>',
          '<ellipse cx="95" cy="62" rx="14" ry="17" fill="#eee8d2" stroke="#627470" stroke-width="3"/>',
          '<g fill="#364b50"><ellipse cx="74" cy="65" rx="5" ry="8"/><ellipse cx="100" cy="64" rx="5" ry="8"/></g>',
          '<path d="M68 85 Q89 96 110 82" fill="none" stroke="#58615a" stroke-width="3" stroke-linecap="round"/>',
          '<path d="M13 140 Q83 124 157 139 L158 151 Q85 171 12 152Z" fill="url(#wood)" stroke="#795642" stroke-width="4"/>',
          '<path d="M32 155 L35 177 H47 L49 160 M122 160 L125 177 H137 L140 154" fill="#795642"/>',
          '<ellipse cx="86" cy="140" rx="25" ry="5" fill="#d7c9a6" stroke="#947d62" stroke-width="2"/>', '</g>']
save("service_customers.svg", 850, 380, p)
