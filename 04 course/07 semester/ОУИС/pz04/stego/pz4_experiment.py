from __future__ import annotations

from pathlib import Path
import csv
import html
import unicodedata

ROOT = Path(__file__).resolve().parent
CONTAINTERS_DIR = ROOT / "containters"
INPUT_DIR = ROOT / "input"
RESULT_DIR = ROOT / "result"

SPACE_0 = "\u0020"   # обычный пробел -> бит 0
SPACE_1 = "\u00A0"   # неразрывный пробел -> бит 1

ZW_0 = "\u200B"      # ZERO WIDTH SPACE -> бит 0
ZW_1 = "\u200C"      # ZERO WIDTH NON-JOINER -> бит 1

LANGUAGES = {
    "English": "container_en.txt",
    "Русский": "container_ru.txt",
}

MESSAGES = {
    "Короткое": "message_short.txt",
    "Среднее": "message_medium.txt",
    "Длинное": "message_long.txt",
}

FILE_NAMES = {
    "English": "en",
    "Русский": "ru",
    "Короткое": "short",
    "Среднее": "medium",
    "Длинное": "long",
    "Замена пробелов": "space",
    "Невидимые символы": "zerowidth",
}


def load_container(language: str) -> str:
    return (CONTAINTERS_DIR / LANGUAGES[language]).read_text(encoding="utf-8")


def load_message(length_name: str) -> str:
    return (INPUT_DIR / MESSAGES[length_name]).read_text(encoding="utf-8").strip()


def message_to_bits(message: str) -> str:
    """
    Формат скрытых данных:
    16 бит длины сообщения + UTF-8 байты самого сообщения.
    """
    payload = message.encode("utf-8")
    data = len(payload).to_bytes(2, byteorder="big") + payload
    return "".join(f"{byte:08b}" for byte in data)


def bits_to_message(bits: str) -> str | None:
    if len(bits) < 16:
        return None

    payload_length = int(bits[:16], 2)
    total_bits = 16 + payload_length * 8

    if len(bits) < total_bits:
        return None

    payload_bits = bits[16:total_bits]

    try:
        payload = bytes(
            int(payload_bits[i:i + 8], 2)
            for i in range(0, len(payload_bits), 8)
        )
        return payload.decode("utf-8")
    except (ValueError, UnicodeDecodeError):
        return None


def encode_space(text: str, message: str) -> str:
    """
    Space Steganography:
    0 -> U+0020
    1 -> U+00A0
    """
    bits = message_to_bits(message)

    if text.count(SPACE_0) < len(bits):
        raise ValueError("В контейнере недостаточно пробелов.")

    result = []
    bit_index = 0

    for ch in text:
        if ch == SPACE_0 and bit_index < len(bits):
            result.append(SPACE_0 if bits[bit_index] == "0" else SPACE_1)
            bit_index += 1
        else:
            result.append(ch)

    return "".join(result)


def decode_space(text: str) -> str | None:
    bits = []

    for ch in text:
        if ch == SPACE_0:
            bits.append("0")
        elif ch == SPACE_1:
            bits.append("1")

    return bits_to_message("".join(bits))


def encode_zerowidth(text: str, message: str) -> str:
    """
    Zero-Width Characters Steganography:
    0 -> U+200B
    1 -> U+200C
    """
    bits = message_to_bits(message)
    capacity = sum(1 for ch in text if not ch.isspace())

    if capacity < len(bits):
        raise ValueError("В контейнере недостаточно позиций.")

    result = []
    bit_index = 0

    for ch in text:
        result.append(ch)

        if not ch.isspace() and bit_index < len(bits):
            result.append(ZW_0 if bits[bit_index] == "0" else ZW_1)
            bit_index += 1

    return "".join(result)


def decode_zerowidth(text: str) -> str | None:
    bits = []

    for ch in text:
        if ch == ZW_0:
            bits.append("0")
        elif ch == ZW_1:
            bits.append("1")

    return bits_to_message("".join(bits))


def normalize_spaces(text: str) -> str:
    # Имитируем редактор, который заменяет NBSP обычным пробелом
    return text.replace(SPACE_1, SPACE_0)


def remove_format_characters(text: str) -> str:
    # U+200B и U+200C относятся к Unicode-категории Cf
    return "".join(ch for ch in text if unicodedata.category(ch) != "Cf")


def clean_plain_text(text: str) -> str:
    # Имитируем очистку текста с нормализацией пробелов
    return text.replace(SPACE_1, SPACE_0)


def save_html(path: Path, text: str) -> None:
    source = (
        '<!doctype html>\n'
        '<html><head><meta charset="utf-8"></head>'
        '<body><pre>'
        + html.escape(text)
        + '</pre></body></html>'
    )
    path.write_text(source, encoding="utf-8")


def read_html(path: Path) -> str:
    source = path.read_text(encoding="utf-8")
    start = source.index("<pre>") + 5
    end = source.index("</pre>")
    return html.unescape(source[start:end])



def capacity_space(text: str) -> int:
    return text.count(SPACE_0)


def capacity_zerowidth(text: str) -> int:
    return sum(1 for ch in text if not ch.isspace())


def useful_payload_bytes(capacity_bits: int) -> int:
    return max(0, (capacity_bits - 16) // 8)


def growth_percent(original: str, encoded: str) -> float:
    before = len(original.encode("utf-8"))
    after = len(encoded.encode("utf-8"))
    return round((after - before) / before * 100, 2)


def create_result_files() -> None:
    RESULT_DIR.mkdir(exist_ok=True)

    for language in LANGUAGES:
        container = load_container(language)

        for length_name in MESSAGES:
            message = load_message(length_name)

            variants = {
                "Замена пробелов": encode_space(container, message),
                "Невидимые символы": encode_zerowidth(container, message),
            }

            for method, encoded in variants.items():
                stem = (
                    f"{FILE_NAMES[language]}_"
                    f"{FILE_NAMES[length_name]}_"
                    f"{FILE_NAMES[method]}"
                )

                (RESULT_DIR / f"{stem}.txt").write_text(encoded, encoding="utf-8")
                save_html(RESULT_DIR / f"{stem}.html", encoded)


def print_input_messages() -> list[tuple]:
    print("=" * 88)
    print("ВХОДНЫЕ СКРЫВАЕМЫЕ СООБЩЕНИЯ")
    print("=" * 88)

    rows = []

    for length_name in MESSAGES:
        message = load_message(length_name)
        payload_bytes = len(message.encode("utf-8"))
        encoded_bits = len(message_to_bits(message))

        rows.append((length_name, message, payload_bytes, encoded_bits))

        print(
            f"{length_name:<8} | "
            f"{payload_bytes:>2} байт | "
            f"{encoded_bits:>3} бит с 16-битным заголовком | "
            f"{message!r}"
        )

    print()
    print(
        "Разница есть: длинное сообщение требует 496 позиций, "
        "среднее 168, короткое 32."
    )
    print(
        "При этом PASS/FAIL после преобразования может совпадать: "
        "если преобразование уничтожает сам тип скрытых символов, "
        "длина сообщения уже не спасает данные."
    )

    return rows


def print_container_info() -> None:
    print("\n" + "=" * 88)
    print("КОНТЕЙНЕРЫ")
    print("=" * 88)

    for language in LANGUAGES:
        text = load_container(language)

        print(
            f"{language:<7} | "
            f"UTF-8 байт: {len(text.encode('utf-8')):>5} | "
            f"пробелов: {capacity_space(text):>4} | "
            f"позиций Zero-Width: {capacity_zerowidth(text):>4}"
        )


def run_capacity_and_growth() -> list[tuple]:
    print("\n" + "=" * 88)
    print("ЁМКОСТЬ И РОСТ РАЗМЕРА")
    print("=" * 88)

    rows = []

    print(
        f"{'Язык':<9} {'Метод':<21} {'Ёмкость':>8} {'Байт':>6} "
        f"{'Короткое':>10} {'Среднее':>10} {'Длинное':>10}"
    )

    for language in LANGUAGES:
        container = load_container(language)

        for method in ("Замена пробелов", "Невидимые символы"):
            if method == "Замена пробелов":
                encoder = encode_space
                capacity = capacity_space(container)
            else:
                encoder = encode_zerowidth
                capacity = capacity_zerowidth(container)

            growth = []

            for length_name in MESSAGES:
                message = load_message(length_name)
                encoded = encoder(container, message)
                growth.append(growth_percent(container, encoded))

            row = (
                language,
                method,
                capacity,
                useful_payload_bytes(capacity),
                *growth,
            )
            rows.append(row)

            print(
                f"{language:<9} {method:<21} {capacity:>8} "
                f"{useful_payload_bytes(capacity):>6} "
                f"{growth[0]:>9.2f}% {growth[1]:>9.2f}% {growth[2]:>9.2f}%"
            )

    return rows


def transform_and_decode(
    language: str,
    length_name: str,
    method: str,
    transformation: str,
) -> str | None:

    container = load_container(language)
    message = load_message(length_name)

    if method == "Замена пробелов":
        encoded = encode_space(container, message)
        decoder = decode_space
    else:
        encoded = encode_zerowidth(container, message)
        decoder = decode_zerowidth

    if transformation == "Без преобразования":
        transformed = encoded

    elif transformation == "HTML, исходный код":
        file_name = (
            f"{FILE_NAMES[language]}_"
            f"{FILE_NAMES[length_name]}_"
            f"{FILE_NAMES[method]}.html"
        )
        path = RESULT_DIR / file_name
        save_html(path, encoded)
        transformed = read_html(path)

    elif transformation == "Нормализация пробелов":
        transformed = normalize_spaces(encoded)

    elif transformation == "Удаление Unicode Cf":
        transformed = remove_format_characters(encoded)

    elif transformation == "Очищенный plain text":
        transformed = clean_plain_text(encoded)


    else:
        raise ValueError(transformation)

    return decoder(transformed)


def run_recovery_tests() -> list[tuple]:
    transformations = [
        "Без преобразования",
        "HTML, исходный код",
        "Нормализация пробелов",
        "Удаление Unicode Cf",
        "Очищенный plain text",
    ]

    methods = ["Замена пробелов", "Невидимые символы"]

    success = {
        transformation: {method: 0 for method in methods}
        for transformation in transformations
    }

    print("\n" + "=" * 88)
    print("ПРОВЕРКА ВОССТАНОВЛЕНИЯ: КАЖДОЕ СООБЩЕНИЕ ОТДЕЛЬНО")
    print("=" * 88)

    for transformation in transformations:
        print(f"\n--- {transformation} ---")

        for language in LANGUAGES:
            for length_name in MESSAGES:
                original = load_message(length_name)

                for method in methods:
                    restored = transform_and_decode(
                        language,
                        length_name,
                        method,
                        transformation,
                    )
                    ok = restored == original

                    if ok:
                        success[transformation][method] += 1

                    status = "PASS" if ok else "FAIL"

                    print(
                        f"[{status}] "
                        f"{language:<7} | {length_name:<8} | "
                        f"{method:<19} | "
                        f"ожидалось {len(message_to_bits(original)):>3} бит"
                    )

    print("\n" + "=" * 88)
    print("ИТОГОВАЯ ДОЛЯ ПОЛНОГО ВОССТАНОВЛЕНИЯ")
    print("=" * 88)

    rows = []

    print(f"{'Преобразование':<42} {'Пробелы':>11} {'Zero-Width':>12}")

    for transformation in transformations:
        space_percent = success[transformation]["Замена пробелов"] / 6 * 100
        zero_percent = success[transformation]["Невидимые символы"] / 6 * 100

        rows.append((transformation, space_percent, zero_percent))

        print(
            f"{transformation:<42} "
            f"{space_percent:>10.1f}% "
            f"{zero_percent:>11.1f}%"
        )

    return rows


def save_csv(message_rows, capacity_rows, recovery_rows) -> None:
    with (RESULT_DIR / "messages.csv").open(
        "w", encoding="utf-8-sig", newline=""
    ) as file:
        writer = csv.writer(file, delimiter=";")
        writer.writerow(["Тип", "Сообщение", "Байт", "Бит с заголовком"])
        writer.writerows(message_rows)

    with (RESULT_DIR / "capacity_and_growth.csv").open(
        "w", encoding="utf-8-sig", newline=""
    ) as file:
        writer = csv.writer(file, delimiter=";")
        writer.writerow([
            "Язык",
            "Метод",
            "Ёмкость, бит",
            "Полезная нагрузка, байт",
            "Рост, короткое",
            "Рост, среднее",
            "Рост, длинное",
        ])

        for row in capacity_rows:
            writer.writerow([
                row[0],
                row[1],
                row[2],
                row[3],
                f"{row[4]:.2f} %",
                f"{row[5]:.2f} %",
                f"{row[6]:.2f} %",
            ])

    with (RESULT_DIR / "recovery.csv").open(
        "w", encoding="utf-8-sig", newline=""
    ) as file:
        writer = csv.writer(file, delimiter=";")
        writer.writerow([
            "Преобразование",
            "Замена пробелов",
            "Невидимые символы",
        ])

        for row in recovery_rows:
            writer.writerow([
                row[0],
                f"{row[1]:.1f} %",
                f"{row[2]:.1f} %",
            ])


def main() -> None:
    RESULT_DIR.mkdir(exist_ok=True)

    message_rows = print_input_messages()
    print_container_info()

    create_result_files()

    capacity_rows = run_capacity_and_growth()
    recovery_rows = run_recovery_tests()

    save_csv(message_rows, capacity_rows, recovery_rows)


if __name__ == "__main__":
    main()
