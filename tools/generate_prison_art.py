"""Original temporary illustrations for the prison episode."""
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets"


def save(name, w, h, content):
    (OUT / (name + ".svg")).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">{content}</svg>',
        encoding="utf-8")


save("prison_hall", 960, 540, """
<defs>
 <linearGradient id="sky" x2="0" y2="1"><stop stop-color="#293e50"/><stop offset="1" stop-color="#779797"/></linearGradient>
 <linearGradient id="floor" x2="0" y2="1"><stop stop-color="#708888"/><stop offset="1" stop-color="#45595f"/></linearGradient>
</defs>
<path d="M0 0H960V540H0Z" fill="url(#sky)"/>
<path d="M0 0H960L565 157H395Z" fill="#435b65"/>
<path d="M0 0L395 157V202L0 540Z M960 0L565 157V202L960 540Z" fill="#536f79"/>
<path d="M0 540L395 195H565L960 540Z" fill="url(#floor)"/>
<path d="M395 157H565V202H395Z" fill="#394e57" stroke="#263b46" stroke-width="4"/>
<path d="M450 197V163Q480 149 510 163V197Z" fill="#233943" stroke="#829c9c" stroke-width="4"/>
<path d="M466 163V195M480 160V195M494 163V195" stroke="#739091" stroke-width="3"/>
<path d="M0 48L395 165M960 48L565 165" stroke="#779096" stroke-width="4"/>
</svg>""")

for index, (skin, shade, shirt, tall) in enumerate([
        ("#83b5a8", "#4b817b", "#597a91", 0),
        ("#b995aa", "#785e88", "#647c86", 1),
        ("#c1a477", "#937346", "#567b83", 2)]):
    head = (f'<ellipse cx="70" cy="65" rx="{26-tall*3}" ry="{32+tall*3}" fill="url(#skin)" stroke="{shade}" stroke-width="4"/>')
    save("prison_inmate_" + str(index), 140, 180, f"""
<defs><linearGradient id="skin" x2=".8" y2="1"><stop stop-color="{skin}"/><stop offset="1" stop-color="{shade}"/></linearGradient></defs>
<path d="M39 170L44 109Q70 93 96 109L104 170Z" fill="{shirt}" stroke="#364f58" stroke-width="4"/>
<path d="M47 120L28 137 22 118 M94 120L112 139 119 117" fill="none" stroke="{shade}" stroke-width="12" stroke-linecap="round"/>
{head}
<g fill="#e1dfbb" stroke="{shade}" stroke-width="2"><ellipse cx="59" cy="61" rx="9" ry="13"/><ellipse cx="79" cy="61" rx="9" ry="13"/></g>
<g fill="#30474b"><ellipse cx="61" cy="64" rx="3" ry="6"/><ellipse cx="81" cy="64" rx="3" ry="6"/></g>
<path d="M55 81Q69 88 86 79" fill="none" stroke="#486361" stroke-width="3"/>
""")

for index, (skin, shade, width, height, hat) in enumerate([
        ("#86b7a4", "#4b8178", 49, 63, "#456b88"),
        ("#ba95b0", "#795f89", 37, 76, "#526b8b"),
        ("#c6a575", "#987449", 58, 57, "#4f6681")]):
    x = 85
    save("prison_officer_" + str(index), 170, 230, f"""
<defs><linearGradient id="skin" x2=".8" y2="1"><stop stop-color="{skin}"/><stop offset="1" stop-color="{shade}"/></linearGradient></defs>
<ellipse cx="85" cy="220" rx="58" ry="7" fill="#253b43" opacity=".35"/>
<path d="M54 162L49 207 37 215Q52 223 65 214L82 175 93 175 109 214Q124 223 137 215L123 207 116 162Z" fill="#354d65" stroke="#293e52" stroke-width="4"/>
<path d="M50 109Q34 116 29 150 M120 109Q137 117 141 150" fill="none" stroke="{shade}" stroke-width="15" stroke-linecap="round"/>
<path d="M46 109Q85 95 124 109L120 170Q85 182 50 170Z" fill="#557f9d" stroke="#34566d" stroke-width="4"/>
<path d="M55 109L83 130 114 108 103 135 84 127 68 135Z" fill="#a2c2d0"/>
<path d="M79 126H90L96 153 85 161 75 153Z" fill="#344e66"/>
<path d="M50 161Q85 174 120 161L120 174Q85 186 50 174Z" fill="#34495b"/>
<ellipse cx="85" cy="78" rx="{width}" ry="{height*0.57}" fill="url(#skin)" stroke="{shade}" stroke-width="4"/>
<g fill="#ede9d0" stroke="{shade}" stroke-width="3"><ellipse cx="72" cy="72" rx="12" ry="16"/><ellipse cx="96" cy="72" rx="12" ry="16"/></g>
<g fill="#30464b"><ellipse cx="75" cy="75" rx="4" ry="8"/><ellipse cx="99" cy="75" rx="4" ry="8"/></g>
<path d="M68 92Q85 102 104 90" fill="none" stroke="{shade}" stroke-width="4"/>
<path d="M42 46Q50 20 85 19Q118 20 130 46L122 56Q85 65 48 56Z" fill="{hat}" stroke="#304e66" stroke-width="4"/>
<path d="M43 47Q85 58 130 47L121 59Q85 68 49 57Z" fill="#354e65"/>
<path d="M79 31L85 27 92 31 90 40 85 45 80 40Z M102 119L109 115 115 119 113 127 108 131 103 127Z" fill="#e0bf76"/>
""")

save("formula_table", 220, 145, """
<ellipse cx="110" cy="135" rx="88" ry="8" fill="#34473f" opacity=".3"/>
<g fill="#9a4f3d" stroke="#703b30" stroke-width="4"><path d="M99 62H120L119 115 153 129Q110 140 67 129L101 115Z"/>
<path d="M22 79H34L36 120 44 131H17L25 120Z M187 79H199L195 120 203 131H176L184 120Z"/></g>
<g fill="#bd6847" stroke="#754233" stroke-width="4"><ellipse cx="28" cy="80" rx="24" ry="9"/><ellipse cx="193" cy="80" rx="24" ry="9"/></g>
<ellipse cx="110" cy="60" rx="87" ry="25" fill="#a54735" stroke="#743b30" stroke-width="5"/>
<ellipse cx="110" cy="54" rx="83" ry="22" fill="#e5b54f" stroke="#a75e35" stroke-width="4"/>
<ellipse cx="110" cy="54" rx="66" ry="16" fill="none" stroke="#f4d276" stroke-width="2"/>
""")

save("karen_computer", 230, 250, """
<defs><linearGradient id="case" x2=".8" y2="1"><stop stop-color="#eea5ca"/><stop offset="1" stop-color="#a44e91"/></linearGradient>
<linearGradient id="screen" x2=".8" y2="1"><stop stop-color="#c5e8ea"/><stop offset="1" stop-color="#65b4c6"/></linearGradient></defs>
<ellipse cx="115" cy="238" rx="80" ry="8" fill="#354b4a" opacity=".3"/>
<path d="M78 194H151L164 226 183 235H47L67 226Z" fill="url(#case)" stroke="#75416e" stroke-width="5"/>
<path d="M31 36Q32 21 49 20H181Q201 21 202 39L207 160Q206 179 189 181H41Q22 180 22 161Z" fill="url(#case)" stroke="#71476f" stroke-width="6"/>
<path d="M43 46Q44 35 58 35H173Q185 35 187 49L190 145Q191 157 177 160H53Q39 159 39 147Z" fill="url(#screen)" stroke="#684c79" stroke-width="5"/>
<g fill="#416d83"><ellipse cx="90" cy="92" rx="6" ry="12"/><ellipse cx="140" cy="92" rx="6" ry="12"/></g>
<path d="M88 121Q114 141 143 119" fill="none" stroke="#47798b" stroke-width="5" stroke-linecap="round"/>
<path d="M59 60Q77 46 99 50" fill="none" stroke="#e0f6f1" stroke-width="4" stroke-linecap="round"/>
<g fill="#e4afd0" stroke="#854f80" stroke-width="2"><circle cx="158" cy="170" r="4"/><circle cx="172" cy="170" r="4"/><circle cx="186" cy="170" r="4"/></g>
<path d="M77 20L65 8 M151 20L164 8" stroke="#875781" stroke-width="5"/><g fill="#e3a8ca"><circle cx="63" cy="7" r="6"/><circle cx="166" cy="7" r="6"/></g>
""")

save("krusty_exterior", 420, 290, """
<defs><linearGradient id="wood" x2=".8" y2="1"><stop stop-color="#c58b58"/><stop offset="1" stop-color="#81513a"/></linearGradient></defs>
<ellipse cx="210" cy="273" rx="185" ry="10" fill="#344743" opacity=".35"/>
<path d="M22 128Q198 163 398 119L373 239Q215 283 50 244Z" fill="url(#wood)" stroke="#694737" stroke-width="6"/>
<path d="M13 120Q203 151 405 112L398 131Q208 173 21 140Z M48 230Q209 264 376 227L373 245Q210 285 51 249Z" fill="#8d5940" stroke="#674332" stroke-width="4"/>
<path d="M47 121V61L213 28 359 63V124Q209 148 47 121Z" fill="#a7b6a4" stroke="#6b5945" stroke-width="5"/>
<path d="M34 65L213 22 372 65 355 78 212 43 48 80Z" fill="#82543d" stroke="#654532" stroke-width="5"/>
<g fill="#6d9c9b" stroke="#685544" stroke-width="5"><circle cx="81" cy="96" r="15"/><circle cx="131" cy="89" r="15"/><circle cx="293" cy="88" r="15"/><circle cx="341" cy="96" r="15"/></g>
<path d="M180 126V88Q212 64 244 88V127Z" fill="#78928d" stroke="#665641" stroke-width="5"/>
<path d="M181 242V170Q211 152 243 169V242Z" fill="#574b3c" stroke="#6b4734" stroke-width="5"/>
<path d="M129 144Q211 154 291 140L289 162Q210 179 131 166Z" fill="#e2bb75" stroke="#805438" stroke-width="4"/>
""")

# Tall fish officers with tinted glasses, blue caps and distinct silhouettes.
for index, (light, dark, width, top) in enumerate([
        ("#e6d45f", "#a48f35", 48, 36),
        ("#a895d0", "#6f609c", 39, 25),
        ("#83bdb0", "#538a80", 55, 45)]):
    left, right = 85-width, 85+width
    save("prison_officer_" + str(index), 170, 230, f"""
<defs><linearGradient id="skin" x2=".8" y2="1"><stop stop-color="{light}"/><stop offset="1" stop-color="{dark}"/></linearGradient></defs>
<ellipse cx="85" cy="220" rx="52" ry="7" fill="#263e48" opacity=".35"/>
<path d="M56 185L49 211 37 217Q47 226 66 217L82 194 M94 193L109 216Q125 224 136 216L122 209 115 184" fill="{dark}" stroke="#425d65" stroke-width="4"/>
<path d="M{left} 93Q{left-12} 124 {left-9} 160 M{right} 93Q{right+12} 124 {right+9} 160" fill="none" stroke="{dark}" stroke-width="12" stroke-linecap="round"/>
<path d="M{left} {top+24}Q85 {top-5} {right} {top+24}L{right+4} 184Q85 203 {left-4} 184Z" fill="url(#skin)" stroke="{dark}" stroke-width="4"/>
<path d="M{left-4} 161Q85 178 {right+4} 161L{right+4} 185Q85 201 {left-4} 185Z" fill="#427b9e" stroke="#315c78" stroke-width="4"/>
<path d="M{left-3} 157Q85 172 {right+3} 157L{right+3} 165Q85 180 {left-3} 165Z" fill="#334d61"/>
<path d="M52 77L80 78 85 85 92 77 119 74 115 91 95 95 85 88 76 96 55 94Z" fill="#343f52" stroke="#26394a" stroke-width="4"/>
<path d="M59 79L67 79 73 93 66 93Z M97 78L104 77 110 91 103 93Z" fill="#95a7b3"/>
<path d="M62 112Q83 99 108 111L104 122Q85 116 65 124Z" fill="#634a52" stroke="{dark}" stroke-width="3"/>
<path d="M68 113Q86 108 103 114L101 118 68 119Z" fill="#eee5ca"/>
<path d="M43 {top+16}Q51 {top-5} 85 {top-9}Q115 {top-5} 128 {top+16}L122 {top+27}Q85 {top+35} 48 {top+26}Z" fill="#447d9e" stroke="#315a77" stroke-width="4"/>
<path d="M44 {top+17}Q85 {top+27} 129 {top+17}L121 {top+29}Q85 {top+36} 49 {top+27}Z" fill="#344b60"/>
<path d="M85 130L90 140 102 142 93 150 95 162 85 156 75 162 77 150 68 142 80 140Z" fill="#e2bb70" stroke="#a27e45" stroke-width="2"/>
""")
