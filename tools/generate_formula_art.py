from pathlib import Path
from math import cos, sin, tau

assets = Path(__file__).resolve().parents[1] / "assets"
room = (assets / "service_room.svg").read_text(encoding="utf-8")
room = room.replace("#b19d78", "#81956c").replace("#786f58", "#536b50")
(assets / "formula_restaurant.svg").write_text(room, encoding="utf-8")

parts = ['''<defs>
<linearGradient id="water" x2="0" y2="1"><stop stop-color="#55b5bb"/><stop offset="1" stop-color="#397fae"/></linearGradient>
<linearGradient id="ground" x2="0" y2="1"><stop stop-color="#c5c099"/><stop offset="1" stop-color="#92987c"/></linearGradient>
</defs><rect width="960" height="540" fill="url(#water)"/>''']
parts.append('<path d="M0 191 L480 155 960 191 V540 H0Z" fill="url(#ground)"/>')
for x in range(15, 960, 105):
    parts.append(f'<circle cx="{x}" cy="{22+(x*7)%89}" r="4" fill="none" stroke="#a2d4c6" opacity=".5" stroke-width="2"/>')
for cx, cy, radius in [(100, 54, 17), (365, 75, 12), (680, 43, 21), (880, 96, 13)]:
    points = []
    for i in range(100):
        a = i*tau/100
        r = radius*(0.72+0.28*cos(5*a))
        points.append(f"{cx+cos(a)*r:.1f},{cy+sin(a)*r:.1f}")
    parts.append(f'<polygon points="{" ".join(points)}" fill="none" stroke="#8dc4b9" opacity=".65" stroke-width="2"/>')
svg = '<svg xmlns="http://www.w3.org/2000/svg" width="960" height="540" viewBox="0 0 960 540">' + "".join(parts) + '</svg>'
(assets / "formula_city.svg").write_text(svg, encoding="utf-8")
