"""Выводит настройки выбранного вида kitty (geninclude в kitty.conf). Выбор — файл look, пишет omarchy-kitty-look."""
import os

HERE = os.path.dirname(os.path.realpath(__file__))


def look():
    """classic или ghostty; нет файла look или в нём что-то другое — ghostty."""
    try:
        with open(os.path.join(HERE, "look"), encoding="utf-8") as f:
            return "classic" if f.read().strip() == "classic" else "ghostty"
    except OSError:
        return "ghostty"


if __name__ == "__main__":
    with open(os.path.join(HERE, f"look-{look()}.conf"), encoding="utf-8") as f:
        print(f.read())
