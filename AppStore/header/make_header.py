#!/usr/bin/env python3
"""App Store のプロダクトページ用ヘッダ画像を書き出す。

    python3 AppStore/header/make_header.py      # 要 Pillow（python3 -m pip install --user pillow）

AppStore/header/out/<lang>/header.png に 3840 x 1646（21:9）の PNG を書く。
header_guide.png は安全領域の枠を重ねた確認用（提出しない）。

App Store Connect の仕様（Creative assets specifications・2026年10月に確認）:
- プロダクトページのヘッダ: 21:9 / 3840 x 1646 px / .jpeg .jpg .png
- アルファチャンネル・透過は不可
- 端末や向きで切り抜き方が変わるので、要の絵と文字は中央の安全領域に置く
  （Apple のテンプレートの ART SAFE AREA は中央の約 1646 x 661 px）
- 価格・URL・他プラットフォームのロゴ・Apple の受賞表記は入れない。文言は各言語に訳す

絵の内容（2026年12月・作り直したアプリに合わせてシンプルに）:
まんなかに、きょうのきぶんの顔の列（記録後の MoodRow と同じ見た目）と見出し。
左右のはしには、アプリのカード（きょうの体重・きぶんのカレンダー）をうすく置く（切れてもよい飾り）。
見出しは毎朝かんたんに記録できること（「かわいい」は絵で伝え、文字では押しすぎない）。もどるまで見守り・セリフなど、かくしている機能は出さない。

絵はアプリと同じキャラ画像（Shared/Characters.xcassets）。
文字はアプリと同じ見え方にする：欧文・数字は SF Pro Rounded（ui-rounded）、日本語はヒラギノ角ゴシック。
HTML に組んで Chrome のヘッドレスで撮り、最後に透過を落として書き出す。
"""

import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent
REPO = ROOT.parents[1]
CHARS = REPO / "Shared" / "Characters.xcassets"
OUT = ROOT / "out"

CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
SIZE = (3840, 1646)
SAFE = (1646, 661)

# アプリの配色（Shared/Theme.swift の Palette）
PAPER = (0xFF, 0xF9, 0xF3)
INK = "#4A3020"
INK_SOFT = "#8C7564"
ROSE = "#E58C86"
ROSE_SOFT = "#F9E1DC"
LINE = "#EADDD1"
MINT_INK = "#3E9B86"
GOLD = "#F3CA89"

FONT = "ui-rounded, 'SF Pro Rounded', 'Hiragino Sans', sans-serif"

COPY = {
    "ja": {
        "lang": "ja",
        "headline": "毎朝の体重を、<em>かんたんに記録</em>",
        "size": 100,
        "sub": "目盛りをすべらせて記録。グラフとカレンダーでふりかえり。",
        "today": "きょうの体重",
        "diff_label": "7日平均から",
        "month": "12月",
        "week": ["日", "月", "火", "水", "木", "金", "土"],
    },
    "en": {
        "lang": "en",
        "headline": "Log your weight, <em>simply</em>",
        "size": 96,
        "sub": "Slide to log. Look back on a graph and calendar.",
        "today": "Today",
        "diff_label": "vs 7-day avg",
        "month": "December",
        "week": ["S", "M", "T", "W", "T", "F", "S"],
    },
}

# 顔の列（いまの顔はまんなか）。かくしている表情（trouble・sleepy・cheer など）は使わない
ROW = ["good", "doya", "happy", "cozy", "surprise"]
# カレンダーのマスに出す顔（None は記録だけ・点）
CAL = [
    None, "good", "happy", None, "hmm", "good", "doya",
    "cozy", None, "good", "tired", "happy", None, "good",
    "happy", "good", None, "doya", "surprise", "good", "happy",
]


def char_uri(name: str, tmp: Path) -> str:
    """キャラ画像の URL。元の PNG は体が透明なので、輪郭の内側を白く塗ったものを tmp に作る
    （色のついた背景に置くと、体に背景の色が透けるため）"""
    image = Image.open(CHARS / f"lg_{name}.imageset" / f"lg_{name}.png").convert("RGBA")
    # 外側（四隅からつながる透明なところ）以外を「内側」とする
    solid = image.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
    margin = Image.new("L", (image.width + 2, image.height + 2), 0)
    margin.paste(solid, (1, 1))
    ImageDraw.floodfill(margin, (0, 0), 128)
    inside = margin.crop((1, 1, image.width + 1, image.height + 1)).point(lambda v: 0 if v == 128 else 255)
    # 輪郭の外へ白がはみ出さないように少し細らせる
    inside = inside.filter(ImageFilter.MinFilter(5))
    filled = Image.new("RGBA", image.size, (255, 255, 255, 0))
    filled.paste((255, 255, 255, 255), mask=inside)
    filled.alpha_composite(image)
    dest = tmp / f"lg_{name}.png"
    filled.save(dest)
    return dest.as_uri()


def face(name: str, d: int, tmp: Path, extra: str = "") -> str:
    return f'<img src="{char_uri(name, tmp)}" style="width:{d}px; height:{d}px; display:block; {extra}">'


def mood_row(tmp: Path) -> str:
    items = []
    for i, name in enumerate(ROW):
        if i == len(ROW) // 2:
            items.append(f'<div class="now">{face(name, 250, tmp)}</div>')
        else:
            items.append(f'<div class="other">{face(name, 180, tmp)}</div>')
    return f'<div class="row">{"".join(items)}</div>'


def weight_card(copy: dict, tmp: Path) -> str:
    return f"""
<div class="card weight" style="left:110px; top:380px; width:800px;">
  <div class="label">{copy['today']}</div>
  <div class="num">57.8<span class="unit">kg</span></div>
  <div class="diff">{copy['diff_label']} <b>−0.4kg</b></div>
  <div class="moodbox">{face('happy', 210, tmp)}</div>
</div>"""


def calendar_card(copy: dict, tmp: Path) -> str:
    heads = "".join(f'<div class="wk">{w}</div>' for w in copy["week"])
    cells = []
    for i, name in enumerate(CAL):
        day = i + 1
        inner = face(name, 92, tmp, "margin: 0 auto;") if name else '<div class="dot"></div>'
        cells.append(f'<div class="cell"><div class="d">{day}</div>{inner}</div>')
    return f"""
<div class="card cal" style="left:2930px; top:390px; width:800px;">
  <div class="label">{copy['month']}</div>
  <div class="grid">{heads}{"".join(cells)}</div>
</div>"""


def heart(x: int, y: int, d: int, color: str = ROSE, rotate: float = 0) -> str:
    return f"""
<svg class="float" style="left:{x - d // 2}px; top:{y - d // 2}px; width:{d}px; height:{d}px; transform: rotate({rotate}deg)"
     viewBox="0 0 100 100"><path d="M50 88 C20 66 4 48 4 30 C4 16 15 6 28 6 C38 6 46 12 50 20 C54 12 62 6 72 6 C85 6 96 16 96 30 C96 48 80 66 50 88Z" fill="{color}"/></svg>"""


def build_html(copy: dict, tmp: Path) -> str:
    w, h = SIZE
    safe_w, safe_h = SAFE
    safe_top = (h - safe_h) // 2
    floats = [
        heart(1560, 520, 54, ROSE_SOFT, -12),
        heart(2300, 470, 44, GOLD, 10),
        heart(2420, 1160, 50, ROSE_SOFT, 14),
        heart(1420, 1180, 40, GOLD, -8),
    ]
    return f"""<!doctype html>
<html lang="{copy['lang']}"><head><meta charset="utf-8">
<style>
html, body {{ margin: 0; padding: 0; }}
body {{
  width: {w}px; height: {h}px; overflow: hidden; position: relative;
  background: rgb{PAPER}; font-family: {FONT}; color: {INK};
}}
.float {{ position: absolute; }}
.blob {{ position: absolute; border-radius: 50%; }}
.card {{
  position: absolute; background: #FFFFFF; border: 8px solid {LINE}; border-radius: 72px;
  padding: 56px 64px; box-sizing: border-box; opacity: 0.95;
  box-shadow: 0 24px 60px rgba(150, 96, 70, 0.08);
}}
.card .label {{ font-size: 50px; font-weight: 800; color: {INK_SOFT}; text-align: center; }}
.weight .num {{ font-size: 200px; font-weight: 900; text-align: center; letter-spacing: -4px; line-height: 1.1; margin-top: 10px; }}
.weight .unit {{ font-size: 70px; font-weight: 800; color: {INK_SOFT}; margin-left: 12px; letter-spacing: 0; }}
.weight .diff {{ font-size: 54px; font-weight: 700; color: {INK_SOFT}; text-align: center; margin-top: 8px; }}
.weight .diff b {{ color: {MINT_INK}; font-weight: 900; }}
.weight .moodbox {{
  margin: 40px auto 0; width: 100%; height: 260px; border-radius: 48px; background: {ROSE_SOFT};
  display: flex; align-items: center; justify-content: center;
}}
.grid {{ display: grid; grid-template-columns: repeat(7, 1fr); gap: 14px 8px; margin-top: 30px; }}
.wk {{ font-size: 40px; font-weight: 800; color: {INK_SOFT}; text-align: center; }}
.cell {{ height: 150px; text-align: center; }}
.cell .d {{ font-size: 38px; font-weight: 800; color: {INK}; }}
.cell .dot {{ width: 18px; height: 18px; border-radius: 50%; background: {ROSE}; margin: 30px auto 0; }}
.center {{
  position: absolute; left: 0; right: 0; top: {safe_top}px; height: {safe_h}px;
  display: flex; flex-direction: column; align-items: center; justify-content: center;
}}
.row {{ display: flex; align-items: center; gap: 28px; }}
.other {{ opacity: 0.9; }}
.now {{
  width: 300px; height: 300px; border-radius: 50%; background: {ROSE_SOFT};
  display: flex; align-items: center; justify-content: center;
}}
.headline {{
  margin-top: 36px; white-space: nowrap; font-size: {copy['size']}px; font-weight: 900; letter-spacing: 0.02em;
}}
.headline em {{ font-style: normal; color: {ROSE}; }}
.sub {{ margin-top: 22px; font-size: 52px; font-weight: 700; color: {INK_SOFT}; white-space: nowrap; }}
.safe {{
  position: absolute; left: {(w - safe_w) // 2}px; top: {safe_top}px;
  width: {safe_w}px; height: {safe_h}px; outline: 4px dashed rgba(0, 120, 255, 0.7);
  display: none;
}}
body.guide .safe {{ display: block; }}
</style></head>
<body>
<div class="blob" style="left:-500px; top:-700px; width:1900px; height:1900px; background: radial-gradient(circle, rgba(249,225,220,0.9) 0%, rgba(249,225,220,0) 68%);"></div>
<div class="blob" style="left:2500px; top:300px; width:2000px; height:2000px; background: radial-gradient(circle, rgba(253,236,210,0.9) 0%, rgba(253,236,210,0) 68%);"></div>
{weight_card(copy, tmp)}
{calendar_card(copy, tmp)}
{''.join(floats)}
<div class="center">
  {mood_row(tmp)}
  <div class="headline">{copy['headline']}</div>
  <div class="sub">{copy['sub']}</div>
</div>
<div class="safe"></div>
<script>if (location.hash === '#guide') document.body.classList.add('guide');</script>
</body></html>"""


def render(html: str, dest: Path, guide: bool = False) -> None:
    with tempfile.TemporaryDirectory() as tmp:
        page = Path(tmp) / "header.html"
        page.write_text(html)
        shot = Path(tmp) / "shot.png"
        url = page.as_uri() + ("#guide" if guide else "")
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
             "--allow-file-access-from-files", "--force-device-scale-factor=1",
             "--virtual-time-budget=3000",
             f"--window-size={SIZE[0]},{SIZE[1]}", f"--screenshot={shot}", url],
            check=True, capture_output=True,
        )
        image = Image.open(shot)
        assert image.size == SIZE, f"撮れた寸法が違う: {image.size}"
        # App Store はアルファを受け付けない。地の色で塗ってから RGB に落とす
        flat = Image.new("RGB", SIZE, PAPER)
        flat.paste(image.convert("RGBA"), mask=image.convert("RGBA").split()[3])
        dest.parent.mkdir(parents=True, exist_ok=True)
        flat.save(dest, optimize=True)


def main() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        for lang, copy in COPY.items():
            html = build_html(copy, Path(tmp))
            render(html, OUT / lang / "header.png")
            # 安全領域を重ねた確認用。提出には使わない
            render(html, OUT / lang / "header_guide.png", guide=True)
            print(f"wrote {OUT / lang / 'header.png'}")


if __name__ == "__main__":
    main()
