"""
Размер шрифта и посадка строки kitty — как у ghostty. Подключён в конце kitty.conf через geninclude: kitty выполняет
файл при каждой загрузке и перезагрузке конфига и читает его вывод как свои настройки.

  font_size, window_padding_width  ghostty домножает размер и отступы на масштаб текста GNOME (omarchy display text size),
                kitty — нет;
  modify_font   высота строки, базовая линия, подчёркивание и зачёркивание: терминалы округляют метрики шрифта
                по-разному, разница 1–5 px. Замеры — ghostty-match.json, пишет ghostty-calibrate.py;
  box_drawing_scale  линии рамок у ghostty толщиной с подчёркивание шрифта.

Шрифта с таким размером нет в замерах — поправляется только высота строки, по метрикам шрифта (kitty округляет вверх,
ghostty — до ближайшего). Любая ошибка — просто без поправки. На macOS поправок нет, размер — прежние 14.
Прежний вид kitty (omarchy-kitty-look classic) — тоже без поправок, только размер.
"""
import json
import math
import os
import re
import struct
import subprocess
import sys

HERE = os.path.dirname(os.path.realpath(__file__))
TABLE = os.path.join(HERE, "ghostty-match.json")


def out(*cmd):
    return subprocess.run(cmd, capture_output=True, text=True, timeout=3).stdout


def setting(name, confs=("kitty.conf", "fonts.conf")):
    """Последнее значение настройки в этих файлах; нет — пустая строка."""
    value = ""
    for conf in confs:
        try:
            with open(os.path.join(HERE, conf), encoding="utf-8") as f:
                found = re.findall(rf"^\s*{name}\s+(.+?)\s*$", f.read(), re.M)
        except OSError:
            continue
        value = found[-1] if found else value
    return value


def text_factor():
    try:
        return float(out("gsettings", "get", "org.gnome.desktop.interface", "text-scaling-factor"))
    except (OSError, ValueError, subprocess.SubprocessError):
        return 1.0


def screen_scale():
    """Масштаб монитора: в фокусе, иначе первый (Hyprland). Не узнали — 1."""
    try:
        mons = json.loads(out("hyprctl", "monitors", "-j"))
        return float(next((m for m in mons if m.get("focused")), mons[0])["scale"])
    except (OSError, ValueError, LookupError, TypeError, subprocess.SubprocessError):
        return 1.0


def padding(factor, scale, pt=None):
    """Отступ окна в pt: ghostty отбрасывает дробную часть пикселя, kitty округляет."""
    if pt is None:
        pt = float(setting("window_padding_width", ("look-ghostty.conf", "style.conf")).split()[0])
    return f"window_padding_width {math.floor(pt * factor * 96 / 72 * scale) * 72 / 96 / scale:g}"


def key(family, ppem):
    return f"{family} @ {ppem:.1f}"


def line_height(family, ppem):
    """Высота строки шрифта в пикселях до округления (таблица hhea обычного начертания); None — шрифта нет."""
    # fc-list, а не fc-match: тот подменяет моноширинные шрифты по правилам fontconfig
    name = re.sub(r"([\\:,-])", r"\\\1", family)
    for style in (":weight=80:slant=0", ""):
        lines = out("fc-list", name + style, "--format", "%{file}|%{index}\n").splitlines()
        if lines:
            break
    else:
        return None
    path, index = lines[0].rsplit("|", 1)
    with open(path, "rb") as f:
        data = f.read()
    start = struct.unpack_from(">I", data, 12 + 4 * (int(index) & 0xFFFF))[0] if data[:4] == b"ttcf" else 0
    tables = {}
    for i in range(struct.unpack_from(">H", data, start + 4)[0]):
        tag, _, offset, _ = struct.unpack_from(">4sIII", data, start + 12 + 16 * i)
        tables[tag] = offset
    upem = struct.unpack_from(">H", data, tables[b"head"] + 18)[0]
    ascent, descent, gap = struct.unpack_from(">hhh", data, tables[b"hhea"] + 4)
    return (ascent - descent + gap) * ppem / upem


def settings(family, size, scale, measured):
    """Строки kitty.conf для шрифта family размером size pt (уже с масштабом текста)."""
    lines = [f"font_size {size:.4f}"]
    ppem = size * 96 / 72 * scale
    m = measured.get(key(family, ppem))
    if m is None:
        height = line_height(family, ppem)
        m = {"cell_height": 0 if height is None else math.floor(height + 0.5) - math.ceil(height - 1 / 64)}
    for name in ("cell_width", "cell_height", "baseline", "underline_position", "strikethrough_position"):
        if m.get(name):
            lines.append(f"modify_font {name} {m[name]}px")
    if m.get("line"):
        pt = m["line"] * 72 / 96 / scale
        lines.append(f"box_drawing_scale {max(1.2, pt):g}, {pt:g}, {pt:g}, {2 * pt:g}")
    return lines


def classic():
    """Выбран прежний вид kitty (файл look, см. look.py)."""
    try:
        with open(os.path.join(HERE, "look"), encoding="utf-8") as f:
            return f.read().strip() == "classic"
    except OSError:
        return False


def classic_size():
    """Размер прежнего вида: 14; заданный через omarchy display text size — как есть, без масштаба текста."""
    grid = setting("font_size", ("fonts.conf",))
    if grid:  # в fonts.conf размер поделён на масштаб текста
        return f"{float(grid) * text_factor():.4g}"
    size = setting("font_size", ("kitty.conf",))
    return "14.0" if not size or float(size) == 12 else size


def main():
    if sys.platform == "darwin":
        if not setting("font_size", ("fonts.conf",)):
            print("font_size 14.0")
        return
    if classic():
        try:
            print(f"font_size {classic_size()}")
        except ValueError:
            pass
        return
    factor, scale = text_factor(), screen_scale()
    try:
        print(padding(factor, scale))
    except (ValueError, IndexError):
        pass
    try:
        size = float(setting("font_size")) * factor
    except ValueError:
        return
    if size <= 0:
        return
    try:
        with open(TABLE, encoding="utf-8") as f:
            measured = json.load(f)
    except (OSError, ValueError):
        measured = {}
    try:
        print("\n".join(settings(setting("font_family"), size, scale, measured)))
    except (OSError, ValueError, LookupError, TypeError, struct.error, subprocess.SubprocessError):
        print(f"font_size {size:.4f}")


if __name__ == "__main__":
    main()
