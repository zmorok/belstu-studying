from __future__ import annotations

from pathlib import Path
from statistics import mean, median
from tempfile import TemporaryDirectory
from time import perf_counter_ns
import html


ROOT = Path(__file__).resolve().parent
CONTAINTERS_DIR = ROOT / "containters"
INPUT_DIR = ROOT / "input"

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

METHODS = {
    "Замена пробелов": "space",
    "Невидимые символы": "zerowidth",
}

READY_SOLUTIONS = {
    "Whitespace": "SNOW — https://github.com/mattkwan-zz/snow",
    "Zero-Width": "ZeroSteg — https://github.com/jasonkimprojects/zerosteg",
}

WARMUP = 30
ITERATIONS = 300


def load_container(language: str) -> str:
    return (CONTAINTERS_DIR / LANGUAGES[language]).read_text(encoding="utf-8")


def load_message(length_name: str) -> str:
    return (INPUT_DIR / MESSAGES[length_name]).read_text(encoding="utf-8").strip()


def message_to_bits(message: str) -> str:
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


def get_codec(method: str):
    if method == "Замена пробелов":
        return encode_space, decode_space
    return encode_zerowidth, decode_zerowidth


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


def benchmark(function, *args) -> dict[str, float]:
    # Прогрев — чтобы первые вызовы не искажали измерения.
    for _ in range(WARMUP):
        function(*args)

    measurements = []

    for _ in range(ITERATIONS):
        start = perf_counter_ns()
        function(*args)
        finish = perf_counter_ns()
        measurements.append((finish - start) / 1000)  # мкс

    return {
        "median_us": median(measurements),
        "mean_us": mean(measurements),
        "min_us": min(measurements),
        "max_us": max(measurements),
    }


def run_performance_experiments() -> list[dict]:
    results = []

    print("\n" + "=" * 92)
    print("1. ПРОИЗВОДИТЕЛЬНОСТЬ")
    print("=" * 92)
    print(
        f"Для каждой операции выполняется {WARMUP} прогревочных "
        f"и {ITERATIONS} измеряемых запусков."
    )

    for language in LANGUAGES:
        container = load_container(language)

        for length_name in MESSAGES:
            message = load_message(length_name)
            bits = len(message_to_bits(message))

            print(
                f"\n{language}, {length_name.lower()} сообщение "
                f"({len(message.encode('utf-8'))} байт, {bits} бит с заголовком):"
            )

            for method in METHODS:
                encoder, decoder = get_codec(method)
                encoded = encoder(container, message)

                embed = benchmark(encoder, container, message)
                extract = benchmark(decoder, encoded)

                results.append({
                    "language": language,
                    "message": length_name,
                    "method": method,
                    "embed_median_us": embed["median_us"],
                    "extract_median_us": extract["median_us"],
                })

                print(f"  {method}:")
                print(
                    f"    встраивание — медиана {embed['median_us']:.2f} мкс, "
                    f"среднее {embed['mean_us']:.2f} мкс"
                )
                print(
                    f"    извлечение  — медиана {extract['median_us']:.2f} мкс, "
                    f"среднее {extract['mean_us']:.2f} мкс"
                )

    return results


def run_universality_experiments() -> list[dict]:
    results = []

    print("\n" + "=" * 92)
    print("2. УНИВЕРСАЛЬНОСТЬ")
    print("=" * 92)
    print("Проверяются TXT UTF-8 и HTML с сохранением исходного кода.")

    with TemporaryDirectory() as tmp:
        tmp_dir = Path(tmp)

        for language in LANGUAGES:
            container = load_container(language)

            for length_name in MESSAGES:
                message = load_message(length_name)

                print(f"\n{language}, {length_name.lower()} сообщение:")

                for method in METHODS:
                    encoder, decoder = get_codec(method)
                    encoded = encoder(container, message)

                    # TXT UTF-8
                    txt_path = tmp_dir / "test.txt"
                    txt_path.write_text(encoded, encoding="utf-8")
                    txt_loaded = txt_path.read_text(encoding="utf-8")
                    txt_ok = decoder(txt_loaded) == message

                    # HTML — проверяется сохранение исходного HTML-кода.
                    html_path = tmp_dir / "test.html"
                    save_html(html_path, encoded)
                    html_loaded = read_html(html_path)
                    html_ok = decoder(html_loaded) == message

                    results.append({
                        "language": language,
                        "message": length_name,
                        "method": method,
                        "txt_ok": txt_ok,
                        "html_ok": html_ok,
                    })

                    print(
                        f"  {method}: "
                        f"TXT {'PASS' if txt_ok else 'FAIL'}, "
                        f"HTML {'PASS' if html_ok else 'FAIL'}"
                    )

    return results


def print_performance_summary(results: list[dict]) -> None:
    print("\n" + "=" * 92)
    print("3. СВОДКА ПО ПРОИЗВОДИТЕЛЬНОСТИ")
    print("=" * 92)

    for method in METHODS:
        embed_values = [
            row["embed_median_us"]
            for row in results
            if row["method"] == method
        ]
        extract_values = [
            row["extract_median_us"]
            for row in results
            if row["method"] == method
        ]

        print(f"\n{method}:")
        print(
            f"  среднее значение медианного времени встраивания: "
            f"{mean(embed_values):.2f} мкс"
        )
        print(
            f"  среднее значение медианного времени извлечения: "
            f"{mean(extract_values):.2f} мкс"
        )


def print_universality_summary(results: list[dict]) -> None:
    print("\n" + "=" * 92)
    print("4. СВОДКА ПО УНИВЕРСАЛЬНОСТИ")
    print("=" * 92)

    for method in METHODS:
        selected = [row for row in results if row["method"] == method]

        txt_success = sum(row["txt_ok"] for row in selected)
        html_success = sum(row["html_ok"] for row in selected)
        total = len(selected)

        print(f"\n{method}:")
        print(f"  TXT UTF-8: {txt_success} из {total} успешных проверок")
        print(f"  HTML:      {html_success} из {total} успешных проверок")


def main() -> None:
    print("=" * 92)
    print("ПРАКТИЧЕСКОЕ ЗАНЯТИЕ №5")
    print("Сравнение производительности и универсальности методов текстовой стеганографии")
    print("=" * 92)

    print("\nГотовые решения того же класса методов:")
    for value in READY_SOLUTIONS.values():
        print(f"  {value}")

    performance_results = run_performance_experiments()
    universality_results = run_universality_experiments()

    print_performance_summary(performance_results)
    print_universality_summary(universality_results)

    print("\n" + "=" * 92)
    print("ГОТОВО")
    print("=" * 92)
    print("Всего экспериментальных конфигураций: 48")
    print("  24 — производительность")
    print("  24 — универсальность")


if __name__ == "__main__":
    main()
