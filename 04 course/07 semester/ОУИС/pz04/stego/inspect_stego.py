from pathlib import Path
import sys
import unicodedata

SPECIAL = {
    " ": "U+0020 обычный пробел",
    "\u00A0": "U+00A0 неразрывный пробел",
    "\u200B": "U+200B ZERO WIDTH SPACE",
    "\u200C": "U+200C ZERO WIDTH NON-JOINER",
}


def main() -> None:
    if len(sys.argv) != 2:
        print("Пример:")
        print("  python inspect_stego.py result/en_short_space.txt")
        print("  python inspect_stego.py result/en_short_zerowidth.txt")
        raise SystemExit(1)

    path = Path(sys.argv[1])
    text = path.read_text(encoding="utf-8")

    print(f"Файл: {path}")
    print(f"Символов: {len(text)}")
    print(f"UTF-8 байт: {len(text.encode('utf-8'))}")

    print("\nСпециальные символы:")
    for ch, description in SPECIAL.items():
        print(f"{description:<34}: {text.count(ch)}")

    print("\nПервые 120 кодовых точек:")
    for index, ch in enumerate(text[:120]):
        code = f"U+{ord(ch):04X}"
        name = unicodedata.name(ch, "NO NAME")
        marker = "  <==" if ch in SPECIAL else ""
        print(f"{index:>3}: {code} {repr(ch):<8} {name}{marker}")

    print("\nФрагмент в escaped-виде:")
    print(text[:220].encode("unicode_escape").decode("ascii"))


if __name__ == "__main__":
    main()
