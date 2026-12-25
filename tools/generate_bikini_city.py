"""Generate original vector scenery for the underwater city."""
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets"


def save(name, w, h, art):
    (OUT / (name + ".svg")).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{art}</svg>',
        encoding="utf-8")


def bolts(points, color="#67818e"):
    return "".join(f'<circle cx="{x}" cy="{y}" r="2.8" fill="{color}" stroke="#354d5c" stroke-width="1"/>'
                   for x, y in points)


for n, (wall, shade, roof) in enumerate([
        ("#c5a5c9", "#907b9f", "#718b42"), ("#d5a17c", "#a27462", "#648742")]):
    def roof_y(x):
        return 140-(x-13)*87/162 if x <= 175 else 53+(x-175)*81/172
    grass = "".join(f'<path d="M{x} {roof_y(x)+8:.1f}l-5 -9 8 6 4 -11" fill="none" stroke="#a9bb62" stroke-width="3"/>'
                    for x in range(25, 333, 22))
    roof_edge = " ".join(f"{x},{roof_y(x)-(5 if i%2 else 1):.1f}"
                         for i, x in enumerate(range(13, 348, 7)))
    wood = "".join(f'<path d="M81 {y}Q179 {y+5} 278 {y}" fill="none" stroke="#a77549" stroke-width="3"/>'
                   for y in range(179, 307, 18))
    save("bikini_house_" + str(n), 360, 390, f"""
<defs>
 <linearGradient id="wall" x2=".8" y2="1"><stop stop-color="{wall}"/><stop offset="1" stop-color="{shade}"/></linearGradient>
 <linearGradient id="wood" x2=".6" y2="1"><stop stop-color="#ab6844"/><stop offset="1" stop-color="#71432e"/></linearGradient>
 <linearGradient id="glass" x2=".7" y2="1"><stop stop-color="#8bc6d1"/><stop offset="1" stop-color="#487793"/></linearGradient>
</defs>
<ellipse cx="180" cy="369" rx="162" ry="13" fill="#334a45" opacity=".28"/>
<path d="M36 146L180 87 324 146 316 353Q175 369 44 352Z" fill="url(#wall)" stroke="#68566b" stroke-width="6"/>
<path d="M35 145L178 84 323 145 315 156 180 109 43 159Z" fill="#786879"/>
<polygon points="{roof_edge} 335,150 178,80 22,157" fill="{roof}" stroke="#506e3b" stroke-width="5" stroke-linejoin="round"/>
<path d="M23 140L176 65 334 136" fill="none" stroke="#9fb35b" stroke-width="7"/>
{grass}
<path d="M73 174Q178 160 286 174L283 343Q175 356 76 342Z" fill="#74503d" stroke="#655047" stroke-width="6"/>
<path d="M81 180Q178 168 278 180L276 336Q178 350 82 336Z" fill="url(#wood)"/>
{wood}
<path d="M112 175L113 340 M245 175L245 340" stroke="#c4945f" stroke-width="5"/>
<path d="M164 311H192" stroke="#dfae6e" stroke-width="5" stroke-linecap="round"/>
<circle cx="180" cy="125" r="26" fill="#78627e" stroke="#69566d" stroke-width="5"/>
<circle cx="180" cy="125" r="19" fill="url(#glass)" stroke="#47687d" stroke-width="4"/>
<path d="M166 120L191 120 M166 130L190 130" stroke="#5b889b" stroke-width="3"/>
{bolts([(42, 159), (316, 158), (47, 343), (311, 343)], "#88738d")}
""")

for n, (light, mid, dark, band) in enumerate([
        ("#9ec9e9", "#568fc6", "#32618e", "#c45e4e"),
        ("#a9c7dc", "#648eb5", "#3b6288", "#be8550")]):
    ports = "".join(
        f'<circle cx="{x}" cy="{y}" r="19" fill="{dark}" stroke="#426681" stroke-width="4"/>'
        f'<circle cx="{x}" cy="{y}" r="13" fill="url(#glass)" stroke="#739ab6" stroke-width="3"/>'
        for x, y in [(104, 139), (180, 148), (255, 139), (115, 221), (247, 221)])
    save("bikini_tower_" + str(n), 360, 420, f"""
<defs><linearGradient id="metal"><stop stop-color="{dark}"/><stop offset=".23" stop-color="{mid}"/><stop offset=".46" stop-color="{light}"/><stop offset=".75" stop-color="{mid}"/><stop offset="1" stop-color="{dark}"/></linearGradient>
<linearGradient id="glass" x2=".8" y2="1"><stop stop-color="#8cbcd9"/><stop offset="1" stop-color="#457393"/></linearGradient></defs>
<ellipse cx="180" cy="396" rx="130" ry="13" fill="#354a50" opacity=".3"/>
<path d="M119 93V53L82 42V17L142 30V91 M229 85V19L249 9V87" fill="{mid}" stroke="{dark}" stroke-width="7" stroke-linejoin="round"/>
<path d="M61 91Q178 62 299 91L270 384Q182 410 91 384Z" fill="url(#metal)" stroke="{dark}" stroke-width="6"/>
<path d="M65 93Q180 116 296 93 M75 180Q181 200 287 180 M85 291Q182 312 278 291" fill="none" stroke="{dark}" stroke-width="4"/>
<path d="M70 172Q180 194 290 172L288 187Q180 210 72 187Z" fill="{band}" stroke="{dark}" stroke-width="3"/>
<path d="M57 83Q179 58 303 83L301 102Q180 128 59 103Z" fill="url(#metal)" stroke="{dark}" stroke-width="5"/>
<path d="M66 81Q180 57 294 81" fill="none" stroke="{light}" stroke-width="5"/>
{ports}
<path d="M149 391V345Q151 310 180 307Q209 311 211 345V391Z" fill="{dark}" stroke="#385b77" stroke-width="5"/>
<path d="M158 389V346Q160 322 180 319Q200 323 202 347V389Z" fill="{mid}" stroke="{light}" stroke-width="3"/>
{bolts([(x, 101) for x in range(77, 291, 22)] + [(x, 193) for x in range(89, 276, 25)], dark)}
""")

save("bikini_office", 360, 420, f"""
<defs><linearGradient id="metal" x2=".8" y2="1"><stop stop-color="#c1a34b"/><stop offset="1" stop-color="#8d7139"/></linearGradient></defs>
<ellipse cx="180" cy="396" rx="139" ry="13" fill="#354a50" opacity=".3"/>
<path d="M164 69L158 21 181 7 191 60 M231 64L242 23 261 18 250 65" fill="#9c8043" stroke="#695733" stroke-width="7"/>
<path d="M53 72L284 61 305 80 288 390 67 390Z" fill="#796337" stroke="#665332" stroke-width="6"/>
<path d="M54 76L282 69 271 391 65 391Z" fill="url(#metal)" stroke="#6e5932" stroke-width="5"/>
<path d="M45 68L284 54 310 69 57 85Z" fill="#b39a51" stroke="#675532" stroke-width="5"/>
<path d="M63 155L278 144 M67 261L274 250" stroke="#806837" stroke-width="4"/>
<g fill="#4a7483" stroke="#72583c" stroke-width="7">
 <path d="M87 105L116 103 116 133 88 135Z M221 102L248 100 247 129 220 132Z"/>
 <path d="M143 184L171 182 171 211 144 213Z M223 213L250 210 249 239 223 241Z"/>
 <path d="M92 288L120 286 120 316 93 318Z"/>
 <path d="M144 390V331L208 326 207 390Z"/>
</g>
{bolts([(66, 91), (268, 82), (72, 382), (264, 382)], "#b9a159")}
""")

for n, stripe in enumerate(["#c8473e", "#dfb848", "#418e64"]):
    art = f"""
<defs><linearGradient id="hull" x2=".4" y2="1"><stop stop-color="#f0ebd8"/><stop offset=".6" stop-color="#d5ddd1"/><stop offset="1" stop-color="#99b2ad"/></linearGradient></defs>
<ellipse cx="121" cy="122" rx="105" ry="8" fill="#263e48" opacity=".3"/>
<g fill="#344752" stroke="#253b46" stroke-width="3"><circle cx="57" cy="112" r="12"/><circle cx="184" cy="112" r="12"/></g>
<g fill="#a2aaa0"><circle cx="57" cy="112" r="5"/><circle cx="184" cy="112" r="5"/></g>
<path d="M14 79L3 77 5 96 17 95 M8 85L1 92 M8 85L1 79" fill="none" stroke="#52666a" stroke-width="4"/>
<path d="M42 70Q70 46 125 48L149 65 210 70 232 84 201 95 35 94Z" fill="#55717a" stroke="#40575c" stroke-width="4"/>
<!-- driver -->
<path d="M81 68L85 41Q108 32 139 40L153 66Z" fill="#83b5b3" fill-opacity=".72" stroke="#547b7d" stroke-width="4"/>
<path d="M91 44L119 39" stroke="#c2ded0" stroke-width="4"/>
<path d="M30 70Q106 82 218 70L234 77Q225 92 197 108Q111 119 35 104Q24 93 22 76Z" fill="url(#hull)" stroke="#50676a" stroke-width="4"/>
<path d="M28 89Q109 104 222 85L207 100Q118 119 35 103Z" fill="{stripe}"/>
<path d="M25 73Q101 88 227 74" fill="none" stroke="#f3e8cd" stroke-width="5"/>
<path d="M67 83L68 95 M74 85L74 96" stroke="#6d8784" stroke-width="2"/>
"""
    skin = ["#83b9aa", "#d18b9e", "#d2ae6c"][n]
    driver = f"""
<path d="M92 65Q89 50 99 44L119 43Q132 51 130 65Z" fill="{stripe}" stroke="#526962" stroke-width="3"/>
<path d="M94 41Q91 24 105 19Q118 15 126 27L133 38 122 42Q117 51 105 49Z" fill="{skin}" stroke="#4d6c68" stroke-width="3"/>
<g fill="#e7e5c7" stroke="#58716c" stroke-width="2"><ellipse cx="106" cy="27" rx="6" ry="9"/><ellipse cx="117" cy="27" rx="6" ry="9"/></g>
<g fill="#344c4b"><ellipse cx="108" cy="29" rx="2.5" ry="4"/><ellipse cx="119" cy="29" rx="2.5" ry="4"/></g>
<path d="M108 41Q118 45 125 39" fill="none" stroke="#526c65" stroke-width="2"/>
"""
    save("boatmobile_" + str(n), 240, 135, art.replace("<!-- driver -->", driver))
    save("boatmobile_parked_" + str(n), 240, 135, art)
