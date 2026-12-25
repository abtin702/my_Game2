"""Remove the old painted driver before drawing the shared character sprite."""
from pathlib import Path

assets = Path(__file__).resolve().parents[1] / "assets"
source = (assets / "sponge_boat.svg").read_text(encoding="utf-8")
start = source.index("<!-- Driver seen from behind -->")
end = source.index('<g fill="#f7c781">', start)
(assets / "sponge_boat_empty.svg").write_text(source[:start] + source[end:], encoding="utf-8")
