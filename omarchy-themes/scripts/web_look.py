"""Общее для omarchy-stylus и omarchy-darkreader: шрифт страниц, облик сайтов из темы и чьи это сайты.

Правило — один сайт, один хозяин. Где стиль Stylus проверен (VERIFIED), Dark Reader выключен: вдвоём они
перекрашивали друг друга (ссылки Википедии снова синие вместо акцента). Остальное красит Dark Reader. Шрифты и облик ставит Stylus везде."""
import re
from pathlib import Path

STOCK_FONT = "Maple Mono NF CN"
# Шрифт текста на сайтах, если он не sans профиля: у Nodes — тот же, что в оболочке.
WEB_TEXT = {"nodes": "IBM Plex Sans"}
# Стили, которые дополняют чужие расширения и сами страницу не красят: сайт остаётся за Dark Reader.
HELPERS = {"indie-wiki-buddy", "shinigami-eyes", "stylus"}
# Стиль отстал от вёрстки и красит страницу наполовину (белые блоки, светлый текст на белом): он не отдаётся, сайт красит
# Dark Reader. Облик темы (@styled) там остаётся.
OUTDATED = {"gmail", "pypi", "deepl", "web-dev", "gleam-run", "freedesktop-org", "have-i-been-pwned", "bstats", "vercel-next-js"}
# Проверено 2026-12-29 (без входа): стиль красит всё сам, Dark Reader не нужен. Остальные — за Cloudflare, со входом или
# красят не всё (Stack Overflow: белые блоки сбоку), — там по-прежнему работают оба.
VERIFIED = {"7tv", "advent-of-code", "alacritty-org", "arch-wiki", "brave-search", "chatgpt", "chess-com", "crates-io",
            "dev-community", "devdocs", "docs-deno-com", "docs-rs", "duckduckgo", "ghostty-org", "github", "go-dev", "google",
            "hackage", "hacker-news", "hoogle", "jisho", "keybr-com", "learn-x-in-y-minutes", "lichess", "listenbrainz",
            "lobsters", "mdbook", "mdn", "modrinth", "neovim-io", "nixos-search", "nixos-wiki", "react-dev", "spotify-web",
            "wikipedia", "youtube"}
# Сайты из встроенного списка тёмных: там Dark Reader сам себя выключает, и цвета остаются чужими. У темы с web.css он
# включается и на них, а краски под палитру подгоняет browser-templates/surfingkeys/web-tint.js. Входа в Discord здесь нет
# нарочно: QR-код там становится тёмным на тёмном.
DARK_SITES = ["store.steampowered.com", "steamcommunity.com", "help.steampowered.com", "hackthebox.com", "www.hackthebox.com",
              "app.hackthebox.com", "academy.hackthebox.com", "account.hackthebox.com", "ctf.hackthebox.com", "0x00sec.org",
              "codepen.io", "codewars.com", "caniuse.com", "brew.sh", "blackarch.org", "developers.cloudflare.com", "crunchyroll.com"]
RX_DOC = re.compile(r"@-moz-document\s+([^{]*)\{")
RX_COND = re.compile(r"(domain|url-prefix|url|regexp)\(\s*(\"(?:[^\"\\]|\\.)*\"|'(?:[^'\\]|\\.)*'|[^)\"']*)\s*\)")


def page_font(cfg):
    return WEB_TEXT.get(cfg.get("profile")) or cfg.get("sans") or STOCK_FONT


def conditions(code):
    """Условия @-moz-document стиля: [(вид, значение)] без повторов."""
    out = []
    for head in RX_DOC.findall(re.sub(r"/\*.*?\*/", "", code, flags=re.S)):
        for kind, value in RX_COND.findall(head):
            value = value.strip()
            if value[:1] in "\"'":
                value = value[1:-1].replace("\\\\", "\\").replace('\\"', '"')   # одиночный «\\/» Stylus оставляет как есть
            if value and (kind, value) not in out:
                out.append((kind, value))
    return out


def dark_reader_patterns(conds):
    """Те же условия в записи списка сайтов Dark Reader: домен — с поддоменами, регулярка — между «/»."""
    out = []
    for kind, value in conds:
        if kind == "domain":
            out += [value, "*." + value]
        elif kind == "regexp":
            out.append("/" + value + "/")
        elif re.match(r"https?://", value):
            out.append("/^" + re.escape(value).replace("/", r"\/") + "/")
    return list(dict.fromkeys(out))


def look_blocks(text, values):
    """Файл web.css темы → [(условия, css)]. {{имя}} — цвет из values, «@styled» вместо условия — все сайты со стилями,
    «@dark» перед условием — только в тёмной теме (разбирает omarchy-stylus)."""
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"\{\{(\w+)\}\}", lambda m: values[m.group(1)], text)
    out, i = [], 0
    while True:
        m = re.compile(r"@-moz-document\s+([^{]*)\{").search(text, i)
        if not m:
            return out
        depth, j = 1, m.end()
        while depth and j < len(text):
            depth += {"{": 1, "}": -1}.get(text[j], 0)
            j += 1
        out.append((m.group(1).strip(), text[m.end():j - 1].strip()))
        i = j


def theme_file(name, theme_dir, theme_name):
    """Файл темы: рабочая копия бывает старше исходной, поэтому сначала каталог самой темы."""
    for p in (Path.home() / ".config/omarchy/themes" / theme_name / name if theme_name else None, theme_dir / name):
        if p and p.is_file():
            return p
    return None


def tint(theme_dir, theme_name, colors):
    """Скрипт для настроек Surfingkeys, который подгоняет краски Dark Reader под палитру. Только у тем с web.css."""
    if not theme_file("web.css", theme_dir, theme_name):
        return ""
    import json
    src = Path(__file__).resolve().parent.parent / "browser-templates/surfingkeys/web-tint.js"
    return src.read_text().replace("__PALETTE__", json.dumps(colors))
