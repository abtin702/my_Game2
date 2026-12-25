"""Original temporary illustrations for the Sandy episode."""
from pathlib import Path
from math import cos, sin, tau
import random

OUT = Path(__file__).resolve().parents[1] / "assets"
random.seed(21)


def save(name, w, h, art):
    (OUT / (name + ".svg")).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{art}</svg>',
        encoding="utf-8")


leaves = []
for _ in range(165):
    x, y = random.randrange(960), random.randrange(290)
    if 300 < x < 640 and y > 115:
        continue
    c = random.choice(["#376e50", "#3e7857", "#315e4b", "#4b805b"])
    leaves.append(f'<path d="M{x} {y}q-10 -14 -18 -3q8 11 18 3q8 -17 18 -11q-3 12 -18 11" fill="{c}" opacity=".72"/>')
grain = []
for x in range(-30, 1010, 27):
    y = 16 + (x*17)%90
    grain.append(f'<path d="M{x} -20 Q{x+30} {y} {x+75} {y+20}" fill="none" stroke="#a36d47" stroke-width="4" opacity=".65"/>')
save("sandy_workshop", 960, 540, """
<defs>
 <linearGradient id="forest" x2="0" y2="1"><stop stop-color="#21483c"/><stop offset="1" stop-color="#354c38"/></linearGradient>
 <linearGradient id="bark" x2="1" y2=".3"><stop stop-color="#543525"/><stop offset=".45" stop-color="#986341"/><stop offset=".75" stop-color="#805033"/><stop offset="1" stop-color="#533124"/></linearGradient>
 <linearGradient id="table" x2=".4" y2="1"><stop stop-color="#cba879"/><stop offset="1" stop-color="#876242"/></linearGradient>
</defs>
<rect width="960" height="540" fill="url(#forest)"/>
""" + "".join(leaves) + """
<path d="M0 0H960V63Q793 28 694 88Q639 125 637 267L655 408 324 408 331 234Q337 109 244 73Q134 22 0 94Z" fill="url(#bark)" stroke="#543727" stroke-width="8"/>
""" + "".join(grain) + """
<path d="M343 350Q356 178 403 132Q454 83 518 95Q606 112 619 225L627 357" fill="none" stroke="#68412c" stroke-width="15"/>
<path d="M367 340Q375 195 417 153Q471 107 525 121Q590 137 598 237" fill="none" stroke="#a67349" stroke-width="6"/>
<g fill="#a67e73" stroke="#694536" stroke-width="3">
 <path d="M340 184l49 9 -3 15 -49 -9Z M567 156l43 -5 3 16 -45 6Z M585 208l39 -2 1 16 -39 3Z"/>
</g>
<g fill="#49382d"><circle cx="345" cy="193" r="3"/><circle cx="380" cy="200" r="3"/><circle cx="577" cy="164" r="3"/><circle cx="614" cy="215" r="3"/></g>
<path d="M0 388L740 342 960 391V540H0Z" fill="#694c38"/>
<path d="M0 407L700 364 960 410 960 540H0Z" fill="#826046"/>
<g stroke="#563d30" stroke-width="5"><path d="M0 443L960 443 M0 501L960 501 M150 408L82 540 M433 386L411 540 M695 369L754 540"/></g>
<!-- Workbench -->
<path d="M0 362L664 322 914 378 249 435Z" fill="url(#table)" stroke="#624633" stroke-width="6"/>
<path d="M0 362L249 435 914 378V414L251 475 0 399Z" fill="#896343" stroke="#624633" stroke-width="5"/>
<path d="M48 368L295 421 M195 357L450 411 M353 347L613 397 M514 337L773 386" stroke="#9e7951" stroke-width="3"/>
<path d="M96 414V540 M260 469V540 M865 420V540" stroke="#624832" stroke-width="23"/>
<path d="M665 396L701 406 M367 433L408 427" stroke="#b48b60" stroke-width="4"/>
""")

# Separate the bench so characters can stand behind it.
workshop_path = OUT / "sandy_workshop.svg"
workshop = workshop_path.read_text(encoding="utf-8")
room, bench = workshop.split("<!-- Workbench -->", 1)
workshop_path.write_text(room + "</svg>", encoding="utf-8")
save("sandy_workbench", 960, 540, """
<defs><linearGradient id="table" x2=".4" y2="1"><stop stop-color="#cba879"/><stop offset="1" stop-color="#876242"/></linearGradient></defs>
""" + bench.rsplit("</svg>", 1)[0])

save("sandy_sprite", 250, 340, """
<defs>
 <linearGradient id="fur" x2=".7" y2="1"><stop stop-color="#d89a50"/><stop offset="1" stop-color="#a86634"/></linearGradient>
 <linearGradient id="suit" x2=".7" y2="1"><stop stop-color="#fff5df"/><stop offset="1" stop-color="#b5c8c0"/></linearGradient>
</defs>
<ellipse cx="123" cy="328" rx="91" ry="9" fill="#334b45" opacity=".3"/>
<path d="M103 249Q34 275 12 230Q-3 197 24 164Q42 145 65 164Q85 183 66 206Q52 217 46 198Q56 231 103 220Z" fill="url(#fur)" stroke="#86562f" stroke-width="5"/>
<path d="M92 271L80 312 61 320Q77 331 103 317L119 281 M142 277L152 313 171 322Q184 329 190 319L168 305 161 273" fill="url(#suit)" stroke="#6c817b" stroke-width="5"/>
<path d="M81 204Q56 212 43 245L65 257 93 231 M161 205Q185 213 201 239L186 257 157 232" fill="url(#suit)" stroke="#70867f" stroke-width="5"/>
<path d="M83 198Q123 188 164 201L172 268Q131 293 78 271Z" fill="url(#suit)" stroke="#70867f" stroke-width="5"/>
<path d="M124 209L129 276" stroke="#82968d" stroke-width="4"/><path d="M126 211l6 8 -6 8 -5 -8Z" fill="#6d827b"/>
<path d="M142 225h20v24h-20Z" fill="#d79c42" stroke="#916b3c" stroke-width="3"/><path d="M147 239l9 -9 3 11Z" fill="#a66142"/>
<path d="M78 192Q123 207 169 191L170 207Q126 222 78 207Z" fill="#c6d5c9" stroke="#637b77" stroke-width="5"/>
<circle cx="123" cy="116" r="94" fill="#a2d9d4" fill-opacity=".12" stroke="#c0e0d6" stroke-width="4"/>
<path d="M75 143Q53 106 76 81L83 67Q78 48 93 45Q108 45 110 64Q130 59 147 67Q157 46 171 51Q183 63 170 81Q191 101 181 133Q172 169 124 179Q89 174 75 143Z" fill="url(#fur)" stroke="#8a592f" stroke-width="4"/>
<path d="M78 131Q86 111 109 119Q127 107 143 119Q166 117 176 135Q168 163 129 171Q94 171 78 145Z" fill="#eac783" stroke="#a57842" stroke-width="3"/>
<g fill="#f3edce" stroke="#725b3c" stroke-width="3"><ellipse cx="110" cy="100" rx="14" ry="20"/><ellipse cx="140" cy="100" rx="14" ry="20"/></g>
<g fill="#34413b"><ellipse cx="114" cy="103" rx="5" ry="9"/><ellipse cx="144" cy="103" rx="5" ry="9"/></g>
<path d="M99 81l-6 -7 M107 79l-3 -8 M150 81l6 -7" stroke="#70513a" stroke-width="3" stroke-linecap="round"/>
<ellipse cx="126" cy="123" rx="11" ry="7" fill="#d88091" stroke="#9b586c" stroke-width="2"/>
<path d="M97 139Q123 157 154 136Q145 163 120 163Q106 158 97 139Z" fill="#7a4332" stroke="#986342" stroke-width="3"/>
<path d="M119 145l12 1 -2 12 -11 -1Z" fill="#f3ecd2"/>
<path d="M63 76Q72 44 91 34" fill="none" stroke="#e2efe2" stroke-width="5" stroke-linecap="round" opacity=".8"/>
<g fill="#d681aa" stroke="#a76091" stroke-width="2">
 <ellipse cx="75" cy="35" rx="9" ry="17" transform="rotate(-35 75 35)"/><ellipse cx="87" cy="30" rx="9" ry="17" transform="rotate(15 87 30)"/>
 <ellipse cx="96" cy="39" rx="9" ry="17" transform="rotate(65 96 39)"/><ellipse cx="82" cy="46" rx="9" ry="15" transform="rotate(-65 82 46)"/>
</g><circle cx="86" cy="37" r="7" fill="#e7b650"/>
""")

sprite_path = OUT / "sandy_sprite.svg"
sprite = sprite_path.read_text(encoding="utf-8")
start = sprite.index('<path d="M75 143')
end = sprite.index('<path d="M63 76')
sprite = (sprite[:start] +
          '<path d="M113 154L112 193Q124 199 137 192L136 154Z" fill="#b77b40" stroke="#875832" stroke-width="3"/>' +
          sprite[end:])
sprite_path.write_text(sprite, encoding="utf-8")

save("sandy_device", 170, 190, """
<defs><linearGradient id="wood"><stop stop-color="#68402c"/><stop offset=".38" stop-color="#a56a42"/><stop offset=".7" stop-color="#835033"/><stop offset="1" stop-color="#593823"/></linearGradient></defs>
<path d="M65 162Q82 153 104 162L109 172Q85 183 59 173Z" fill="#63412e" stroke="#4b3023" stroke-width="4"/>
<path d="M81 130L82 163 92 163 94 130Z" fill="#68452d"/>
<path d="M29 56Q85 43 142 56L133 132Q83 149 36 132Z" fill="url(#wood)" stroke="#593823" stroke-width="4"/>
<g fill="none" stroke="#603b28" stroke-width="3"><path d="M42 60q13 35 4 72 M58 58q-4 41 6 76 M79 57q12 40 0 80 M105 57q-8 39 1 78 M128 59q-8 42 -3 70"/></g>
<ellipse cx="85" cy="55" rx="57" ry="12" fill="#925831" stroke="#583622" stroke-width="4"/>
<path d="M73 46h24l-4 -9H78Z" fill="#b9c9b9" stroke="#6d8d85" stroke-width="3"/>
<path d="M85 38Q64 34 71 22Q76 15 85 5Q83 20 95 23Q105 35 85 38Z" fill="#6ebee4" stroke="#388cad" stroke-width="3"/>
<path d="M85 35Q77 30 85 22Q94 31 85 35Z" fill="#b1e3ee"/>
<path d="M129 111Q144 106 151 121T169 133" fill="none" stroke="#344b58" stroke-width="16"/>
<path d="M129 111Q144 106 151 121T169 133" fill="none" stroke="#627e88" stroke-width="10"/>
<path d="M141 110l-3 12 M151 117l-6 10 M160 128l-4 9" stroke="#385361" stroke-width="3"/>
""")

save("sandy_dome", 410, 290, """
<defs><linearGradient id="g" x2=".7" y2="1"><stop stop-color="#b7e0d4"/><stop offset=".5" stop-color="#7eb8c2"/><stop offset="1" stop-color="#4f879b"/></linearGradient></defs>
<ellipse cx="207" cy="273" rx="195" ry="12" fill="#345843" opacity=".3"/>
<path d="M18 238L30 144 129 50 294 45 385 131 398 237 290 266Z" fill="url(#g)" stroke="#587b91" stroke-width="7"/>
<g fill="none" stroke="#60859b" stroke-width="6">
 <path d="M30 144L290 148 385 131 M129 50L221 148 216 251 M211 47L290 148 290 265 M294 45L290 148 M80 96L339 90"/>
 <path d="M26 179L289 185 389 169 M22 211L289 224 394 204 M79 139L71 247 M132 145L126 254 M180 145L177 260 M340 139L345 249"/>
</g>
<path d="M302 261V171L348 159 352 251Z" fill="#47768d" stroke="#60859b" stroke-width="6"/>
<path d="M315 255V180L342 173 345 248Z" fill="#83b8be" stroke="#60859b" stroke-width="4"/>
<path d="M45 151L116 78 M148 65L213 133 M301 63L365 124" stroke="#d4e8d8" stroke-width="5" opacity=".6"/>
""")

save("sandy_grass", 960, 540, """
<defs>
 <linearGradient id="water" x2="0" y2="1"><stop stop-color="#46aeb7"/><stop offset="1" stop-color="#4989b3"/></linearGradient>
 <linearGradient id="lawn" x2="0" y2="1"><stop stop-color="#6c9d4c"/><stop offset="1" stop-color="#36863d"/></linearGradient>
</defs>
<rect width="960" height="540" fill="url(#water)"/>
<path d="M0 151Q90 126 186 147T385 140T590 145T780 136T960 144V220H0Z" fill="#699f9e"/>
<path d="M0 167Q160 146 335 163T650 156T960 155V540H0Z" fill="url(#lawn)"/>
""" + "".join(
    '<polygon points="' + " ".join(
        f"{cx+cos(i*tau/100)*r*(.72+.28*cos(i*tau/20)):.1f},{cy+sin(i*tau/100)*r*(.72+.28*cos(i*tau/20)):.1f}"
        for i in range(100)) + f'" fill="none" stroke="{color}" stroke-width="3" opacity=".7"/>'
    for cx, cy, r, color in [(95,65,28,"#a4cd92"),(338,45,19,"#9bd4c8"),(645,70,30,"#7ab3d0"),(864,42,21,"#a1ca92")]
) + "".join(
    f'<path d="M{x} 180l-4 -11 7 9 3 -14 3 13 7 -8" fill="none" stroke="#50863a" stroke-width="3"/>'
    for x in range(0, 960, 29)
))

save("sandy_acorn", 100, 120, """
<defs><linearGradient id="n" x2=".7" y2="1"><stop stop-color="#c78b4b"/><stop offset="1" stop-color="#895130"/></linearGradient></defs>
<path d="M18 49Q15 89 49 111Q82 89 82 49Z" fill="url(#n)" stroke="#70452b" stroke-width="4"/>
<path d="M10 50Q11 19 50 17Q90 18 90 49Q50 64 10 50Z" fill="#79502e" stroke="#5c3a25" stroke-width="4"/>
<path d="M47 19L50 5 60 2 58 20" fill="#71502d" stroke="#5c3a25" stroke-width="4"/>
<path d="M18 34l21 20 M31 24l27 30 M48 22l27 30 M66 24l18 18 M21 48l19 -26 M40 55l23 -32 M61 55l20 -24" stroke="#a37743" stroke-width="3"/>
""")
save("sandy_ball", 120, 120, """
<defs><radialGradient id="b" cx=".35" cy=".28"><stop stop-color="#b8d875"/><stop offset="1" stop-color="#589a4e"/></radialGradient></defs>
<circle cx="60" cy="59" r="53" fill="url(#b)" stroke="#477b42" stroke-width="5"/>
<path d="M12 57Q59 80 109 56 M20 32Q61 52 100 30 M22 85Q63 102 97 86" fill="none" stroke="#83af58" stroke-width="4"/>
""")
save("sandy_grass_clump", 110, 75, """
<ellipse cx="55" cy="67" rx="45" ry="6" fill="#326e36" opacity=".35"/>
<path d="M20 65Q26 38 11 22Q37 33 40 62Q38 27 47 7Q48 35 54 62Q63 23 84 14Q67 38 66 64Q78 40 101 34Q82 51 79 66Z" fill="#4a903e" stroke="#387c38" stroke-width="3"/>
<path d="M32 60Q32 41 22 32 M49 58L48 25 M61 57Q68 33 77 25 M73 60L90 43" fill="none" stroke="#78ab4f" stroke-width="3"/>
""")

save("sponge_sprite", 170, 245, """
<defs><linearGradient id="y" x2=".8" y2="1"><stop stop-color="#f8df5f"/><stop offset="1" stop-color="#d7a833"/></linearGradient></defs>
<ellipse cx="85" cy="236" rx="60" ry="7" fill="#334a45" opacity=".3"/>
<path d="M56 185L55 220 45 226 M109 185L111 220 124 226" fill="none" stroke="#e1b54a" stroke-width="9"/>
<path d="M51 203H63V221H49Z M104 203H116L119 221H106Z" fill="#e1e4ce" stroke="#778678" stroke-width="2"/>
<path d="M49 218Q30 220 28 230Q41 239 65 229L66 221Z M115 219Q137 217 145 230Q133 238 106 229Z" fill="#344348" stroke="#26363c" stroke-width="4"/>
<path d="M34 129Q20 142 18 174 M135 130Q151 144 153 170" fill="none" stroke="#e6bb48" stroke-width="9" stroke-linecap="round"/>
<path d="M28 34Q38 25 48 31Q59 23 72 30Q86 21 99 30Q114 23 128 30Q145 24 146 39L141 150Q85 163 25 150Z" fill="url(#y)" stroke="#a57e2e" stroke-width="5"/>
<g fill="#bba340" opacity=".8"><ellipse cx="41" cy="49" rx="8" ry="11"/><ellipse cx="123" cy="43" rx="9" ry="6"/><ellipse cx="39" cy="111" rx="7" ry="10"/><ellipse cx="126" cy="118" rx="7" ry="9"/><circle cx="55" cy="135" r="5"/></g>
<path d="M25 146Q85 156 141 146L140 167Q84 175 26 166Z" fill="#f3edda" stroke="#867955" stroke-width="3"/>
<path d="M26 166Q85 176 140 166L138 193H29Z" fill="#a16b3f" stroke="#654b34" stroke-width="4"/>
<path d="M30 173H54 M73 176H96 M114 173H137" stroke="#4b3931" stroke-width="5"/>
<path d="M76 155H91L88 163 95 178 84 186 74 178 81 163Z" fill="#c64b39" stroke="#944033" stroke-width="2"/>
<g fill="#f2f1d8" stroke="#8c793f" stroke-width="3"><ellipse cx="66" cy="76" rx="23" ry="29"/><ellipse cx="104" cy="76" rx="23" ry="29"/></g>
<g fill="#68a3b2" stroke="#426b7c" stroke-width="2"><ellipse cx="72" cy="79" rx="10" ry="15"/><ellipse cx="110" cy="79" rx="10" ry="15"/></g>
<g fill="#35464a"><ellipse cx="74" cy="81" rx="5" ry="9"/><ellipse cx="112" cy="81" rx="5" ry="9"/></g>
<path d="M50 53l-6 -8 M63 48l-2 -10 M108 48l4 -10 M119 53l7 -8" stroke="#6b5733" stroke-width="3" stroke-linecap="round"/>
<path d="M50 111Q83 133 119 110Q111 139 83 140Q59 136 50 111Z" fill="#805044" stroke="#9e7437" stroke-width="3"/>
<path d="M69 118h14v16H69Z M86 118h14v16H86Z" fill="#f3edd6"/>
<ellipse cx="85" cy="103" rx="9" ry="6" fill="#e1b345" stroke="#a78132" stroke-width="2"/>
""")
