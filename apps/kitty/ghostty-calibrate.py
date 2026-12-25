#!/usr/bin/python3
"""
Замеры для ghostty-match.py: чем посадка строки у kitty отличается от ghostty на каждом шрифте терминала.

  ghostty-calibrate.py                  все шрифты из omarchy-font-profile → ghostty-match.json
  ghostty-calibrate.py "Шрифт" …        только эти (размер — обычный), остальные записи остаются
  ghostty-calibrate.py --check […]      ничего не писать: сравнить терминалы с уже записанными поправками

Посадка зависит и от шрифта, назначенного в fontconfig как monospace, а его задаёт профиль. Поэтому каждый шрифт
меряется со своим fontconfig — как при включённом профиле; какой профиль стоит сейчас, неважно.

Повторить после смены масштаба текста или монитора и для нового шрифта. Открывает окна на столе 9 (около полуминуты) и
возвращается на прежний; если стол переключить — останавливается, ничего не записав. Нужны Hyprland, grim, numpy и Pillow.
"""
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from xml.sax.saxutils import escape

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("ghostty_match", HERE / "ghostty-match.py")
match = importlib.util.module_from_spec(spec)
sys.dont_write_bytecode = True
spec.loader.exec_module(match)

DESK = 9
# буквы красным, подчёркивание зелёным, зачёркивание синим — каждая строка меряется по своему цвету
PROBE = r'''printf '\e[?25l\e[2J\e[H\e[31mHHHH\e[0m\n\e[4;32m    \e[0m\n\e[9;34m    \e[0m'
IFS= read -rs -t 3 -d t -p "$(printf '\e[16t')" a; printf '%s' "${a##*[}" >"$1"; sleep 9
'''


def sh(*cmd):
    return subprocess.run(cmd, capture_output=True, text=True).stdout


def desk():
    return json.loads(sh("hyprctl", "activeworkspace", "-j"))["id"]


def focus(n):
    sh("hyprctl", "eval", f"hl.dispatch(hl.dsp.focus({{ workspace = '{n}' }}))")


def profile_fonts(factor):
    """(шрифт, размер в конфиге) всех профилей; особые размеры — как в term_fonts omarchy-font-profile."""
    base = float(match.setting("font_size", ("kitty.conf",)))
    fonts = {}
    for line in sh("omarchy-font-profile", "list").splitlines():
        name, _, _, _, mono, *_ = line.split("\t")
        size = 15 / factor if re.match(r"dots-all-(test|lumen)|lumen$", name) else 18 / factor if mono == "VT323 HEX" else base
        fonts[mono, round(size, 4)] = None
    have = {f.strip() for l in sh("fc-list", ":", "family").splitlines() for f in l.split(",")}
    return [f for f in fonts if f[0] in have]


def rows(png):
    """Первая и последняя строка пикселей букв, подчёркивания и зачёркивания."""
    a = np.asarray(Image.open(png).convert("RGB")).astype(int)[8:, 8:]
    res = []
    for c in range(3):
        others = np.delete(a, c, axis=2).max(axis=2)
        found = np.where(((a[..., c] > 130) & (others < 90)).sum(axis=1) > 6)[0]
        if not len(found):
            return None
        res.append((int(found[0]) + 8, int(found[-1]) + 8))
    return res


# то же, что пишет omarchy-font-profile: шрифт профиля — первым для monospace (и для sans-serif)
FONTCONFIG = """<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "fonts.dtd">
<fontconfig>
""" + "".join(f"""  <match target="pattern">
    <test name="family" qual="any"><string>{alias}</string></test>
    <edit name="family" mode="prepend_first" binding="strong"><string>%s</string></edit>
  </match>
""" for alias in ("monospace", "sans-serif")) + "</fontconfig>\n"


def launch(tmp, i, family, size, lines, pad):
    """Пара окон ghostty + kitty с одним шрифтом."""
    xdg, k = tmp / f"x{i}", tmp / f"k{i}"
    g = xdg / "ghostty"
    for d in (g, k, xdg / "fontconfig"):
        d.mkdir(parents=True)
    (xdg / "fontconfig" / "fonts.conf").write_text(FONTCONFIG % (escape(family), escape(family)))
    (g / "config").write_text(f"font-family = {family}\nfont-size = {size}\nwindow-decoration = false\nwindow-padding-x = 2\nwindow-padding-y = 2\nbackground = #000000\n"
                              "palette = 1=#ff0000\npalette = 2=#00ff00\npalette = 4=#0000ff\n")
    (k / "kitty.conf").write_text(f"font_family {family}\n{pad}\nplacement_strategy top-left\nunderline_exclusion 0\n"
                                  "background #000000\ncolor1 #ff0000\ncolor2 #00ff00\ncolor4 #0000ff\n" + "\n".join(lines) + "\n")
    for kind, cmd, env in (("g", ["ghostty", "--gtk-single-instance=false", "--class=org.omarchy.calibrate", "-e"], {"XDG_CONFIG_HOME": str(xdg)}),
                           ("k", ["kitty", "--class", "org.omarchy.calibrate"], {"XDG_CONFIG_HOME": str(xdg), "KITTY_CONFIG_DIRECTORY": str(k)})):
        cell = tmp / f"{kind}{i}.cell"
        yield kind, i, cell, subprocess.Popen(cmd + ["bash", str(tmp / "probe.sh"), str(cell)], env={**os.environ, **env},
                                              stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def measure(jobs):
    """jobs: [(шрифт, размер, строки kitty.conf)] → [{'g': (ячейка, строки), 'k': …}]"""
    res = [{} for _ in jobs]
    pad = match.padding(match.text_factor(), match.screen_scale(), 2)
    prev, open_ = desk(), []
    with tempfile.TemporaryDirectory(prefix="ghostty-calibrate.") as tmp:
        tmp = Path(tmp)
        (tmp / "probe.sh").write_text(PROBE)
        try:
            focus(DESK)
            time.sleep(0.4)
            for start in range(0, len(jobs), 2):
                if desk() != DESK:
                    sys.exit("Стол переключили — остановлено, ничего не записано.")
                open_ = [w for i in range(start, min(start + 2, len(jobs))) for w in launch(tmp, i, *jobs[i], pad)]
                end = time.time() + 5
                while time.time() < end and not all(c.exists() and c.stat().st_size for _, _, c, _ in open_):
                    time.sleep(0.05)
                time.sleep(0.7)  # окна встают на место с анимацией
                if desk() != DESK:
                    sys.exit("Стол переключили — остановлено, ничего не записано.")
                at = {c["pid"]: c["at"] for c in json.loads(sh("hyprctl", "clients", "-j"))}
                for kind, i, cell, p in open_:
                    if p.pid in at and cell.exists():
                        png = tmp / f"{kind}{i}.png"
                        sh("grim", "-g", "{},{} 200x110".format(*at[p.pid]), str(png))
                        found = rows(png)
                        if found:
                            height, width = cell.read_text().removeprefix("6;").split(";")
                            res[i][kind] = (int(height), int(width)), found
                for *_, p in open_:
                    p.terminate()
                time.sleep(0.25)
        finally:
            for *_, p in open_:
                if p.poll() is None:
                    p.terminate()
            focus(prev)
    return res


def main(argv):
    check = "--check" in argv
    names = [a for a in argv if a != "--check"]
    factor, scale = match.text_factor(), match.screen_scale()
    base = float(match.setting("font_size", ("kitty.conf",)))
    fonts = [(n, base) for n in names] or profile_fonts(factor)
    table = json.loads((HERE / "ghostty-match.json").read_text()) if (HERE / "ghostty-match.json").exists() else {}
    # поправки меряются от чистого kitty: без замеров, только размер
    jobs = [(f, s, match.settings(f, s * factor, scale, table) if check else [f"font_size {s * factor:.4f}"]) for f, s in fonts]
    same = 0
    for (family, size), r in zip(fonts, measure(jobs)):
        if len(r) < 2:
            print(f"?  {family}: не удалось измерить")
            continue
        (gc, g), (kc, k) = r["g"], r["k"]
        if check:
            # верх букв не сравниваем: его полупрозрачный ряд пикселей бывает на самом пороге яркости
            ok = (gc, g[0][1], g[1:]) == (kc, k[0][1], k[1:])
            same += ok
            print(f"{'=' if ok else '≠'}  {family} {size:g}" + ("" if ok else f": ghostty {gc} {g}, kitty {kc} {k}"))
            continue
        # строки 2 и 3 сдвинуты ещё и разницей высоты ячейки
        dh = gc[0] - kc[0]
        shift = g[0][1] - k[0][1]
        entry = {"cell_width": gc[1] - kc[1], "cell_height": dh, "baseline": -shift, "underline_position": g[1][0] - k[1][0] - dh - shift,
                 "strikethrough_position": g[2][0] - k[2][0] - 2 * dh - shift, "line": g[1][1] - g[1][0] + 1}
        table[match.key(family, size * factor * 96 / 72 * scale)] = entry
        print(f"{family} {size:g}: {entry}")
    if check:
        print(f"совпало: {same} из {len(fonts)}")
        return same != len(fonts)
    for entry in table.values():  # нулевые поправки не храним
        for name in [n for n, v in entry.items() if not v]:
            del entry[name]
    body = ",\n".join(f"  {json.dumps(k, ensure_ascii=False)}: {json.dumps(v)}" for k, v in sorted(table.items()))
    (HERE / "ghostty-match.json").write_text("{\n" + body + "\n}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
