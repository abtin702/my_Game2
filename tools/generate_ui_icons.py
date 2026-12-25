"""Generate a unified set of cartoon-outlined underwater UI icons for the game."""

from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "ui"
OUT.mkdir(parents=True, exist_ok=True)

OUTLINE = "#0d2f40"
WHITE = "#f4fbf8"
GOLD = "#ffd859"
GOLD_DARK = "#e09f2d"
TEAL = "#5be2c8"
CORAL = "#ff7d6b"

def svg(body: str) -> str:
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" '
        'fill="none" stroke-linecap="round" stroke-linejoin="round">\n'
        f"{body}\n</svg>\n"
    )

ICONS = {
    "icon_play": svg(f'''
  <circle cx="32" cy="32" r="26" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M18 19a18 18 0 0 1 16-8" stroke="{WHITE}" stroke-width="4" opacity="0.7"/>
  <path d="M26 20l20 12-20 12z" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="4"/>
'''),
    "icon_chapters": svg(f'''
  <rect x="8" y="13" width="48" height="38" rx="9" fill="#32b8d4" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M24 13v38M40 13v38" stroke="{OUTLINE}" stroke-width="4"/>
  <path d="M16 25l4 4 4-4M44 37l4-4 4 4" stroke="{GOLD}" stroke-width="4"/>
  <circle cx="32" cy="32" r="5" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="3.5"/>
'''),
    "icon_settings": svg(f'''
  <circle cx="32" cy="32" r="22" fill="#8fd3e0" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M32 6v7M32 51v7M6 32h7M51 32h7M14 14l5 5M45 45l5 5M50 14l-5 5M19 45l-5 5" stroke="{OUTLINE}" stroke-width="7"/>
  <path d="M32 6v7M32 51v7M6 32h7M51 32h7M14 14l5 5M45 45l5 5M50 14l-5 5M19 45l-5 5" stroke="#bfeaf2" stroke-width="3.5"/>
  <circle cx="32" cy="32" r="10" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="4.5"/>
  <circle cx="29" cy="29" r="2.5" fill="{WHITE}" opacity="0.8"/>
'''),
    "icon_tutorial": svg(f'''
  <circle cx="32" cy="32" r="26" fill="{TEAL}" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M23 24c0-5.5 4.2-9 9.2-9 5.3 0 9.3 3.3 9.3 8.1 0 4.6-3.3 6.7-6.4 8.2-2.2 1.1-3.1 2.4-3.1 4.8" stroke="{OUTLINE}" stroke-width="6.5"/>
  <path d="M23 24c0-5.5 4.2-9 9.2-9 5.3 0 9.3 3.3 9.3 8.1 0 4.6-3.3 6.7-6.4 8.2-2.2 1.1-3.1 2.4-3.1 4.8" stroke="{WHITE}" stroke-width="3.5"/>
  <circle cx="32" cy="45" r="4" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="3.5"/>
'''),
    "icon_back": svg(f'''
  <circle cx="32" cy="32" r="26" fill="#469cb8" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M36 20L22 32l14 12" stroke="{OUTLINE}" stroke-width="8"/>
  <path d="M36 20L22 32l14 12" stroke="{WHITE}" stroke-width="4.5"/>
  <path d="M24 32h18" stroke="{WHITE}" stroke-width="4.5"/>
'''),
    "icon_pause": svg(f'''
  <circle cx="32" cy="32" r="26" fill="#469cb8" stroke="{OUTLINE}" stroke-width="5"/>
  <rect x="21" y="18" width="9" height="28" rx="4" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="4"/>
  <rect x="34" y="18" width="9" height="28" rx="4" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="4"/>
'''),
    "icon_retry": svg(f'''
  <circle cx="32" cy="32" r="26" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M44 26a13 13 0 1 0 1 12" stroke="{OUTLINE}" stroke-width="7"/>
  <path d="M44 26a13 13 0 1 0 1 12" stroke="{WHITE}" stroke-width="3.5"/>
  <path d="M38 17l9 9-12 2z" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="3.5"/>
'''),
    "icon_home": svg(f'''
  <path d="M12 30L32 12l20 18v21a5 5 0 0 1-5 5H17a5 5 0 0 1-5-5z" fill="#52c7b8" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M8 31L32 10l24 21" stroke="{GOLD}" stroke-width="6"/>
  <path d="M8 31L32 10l24 21" stroke="{OUTLINE}" stroke-width="2.5"/>
  <rect x="25" y="36" width="14" height="20" rx="4" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="4"/>
'''),
    "icon_lock": svg(f'''
  <path d="M20 28v-8a12 12 0 0 1 24 0v8" stroke="{OUTLINE}" stroke-width="8"/>
  <path d="M20 28v-8a12 12 0 0 1 24 0v8" stroke="#c7dce3" stroke-width="4"/>
  <rect x="14" y="27" width="36" height="27" rx="8" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="5"/>
  <circle cx="32" cy="39" r="4" fill="{OUTLINE}"/>
  <path d="M32 41v6" stroke="{OUTLINE}" stroke-width="4"/>
'''),
    "icon_check": svg(f'''
  <circle cx="32" cy="32" r="25" fill="#46d48a" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M19 33l9 9 18-19" stroke="{OUTLINE}" stroke-width="8"/>
  <path d="M19 33l9 9 18-19" stroke="{WHITE}" stroke-width="4.5"/>
'''),
    "icon_ad": svg(f'''
  <rect x="8" y="15" width="48" height="34" rx="9" fill="{CORAL}" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M27 24l15 8-15 8z" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="4"/>
  <circle cx="50" cy="14" r="6" fill="{GOLD}" stroke="{OUTLINE}" stroke-width="3.5"/>
'''),
    "icon_speed": svg(f'''
  <circle cx="32" cy="34" r="23" fill="#2c7fa1" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M17 42a18 18 0 0 1 30 0" stroke="{GOLD}" stroke-width="6"/>
  <path d="M32 36l11-12" stroke="{CORAL}" stroke-width="5"/>
  <circle cx="32" cy="36" r="5" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="3.5"/>
'''),
    "icon_boat": svg(f'''
  <path d="M10 34h44l-7 16H17z" fill="{CORAL}" stroke="{OUTLINE}" stroke-width="5"/>
  <path d="M16 34l6-12h18l8 12" fill="{WHITE}" stroke="{OUTLINE}" stroke-width="4.5"/>
  <rect x="24" y="25" width="14" height="7" rx="2" fill="#89e3f5" stroke="{OUTLINE}" stroke-width="3"/>
  <circle cx="22" cy="42" r="3" fill="{GOLD}"/>
  <circle cx="42" cy="42" r="3" fill="{GOLD}"/>
'''),
}

for name, content in ICONS.items():
    (OUT / f"{name}.svg").write_text(content, encoding="utf-8")

print(f"Generated {len(ICONS)} UI icons in {OUT}")
