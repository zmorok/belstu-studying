using System.Diagnostics;
using System.Numerics;
using System.Security.Cryptography;
using System.Text;

internal static class Program
{
    private const string DefaultRussianText = "Жук Дмитрий Сергеевич";
    private const string DefaultAsciiText = "Zhuk Dmitry Sergeevich";

    private const int RsaBits = 1024;
    private const int ElGamalBits = 1024;

    private static readonly RandomNumberGenerator Rng = RandomNumberGenerator.Create();

    private static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        while (true)
        {
            Console.WriteLine("1 — Таблица времени вычисления y = a^x mod n");
            Console.WriteLine("2 — RSA и Эль-Гамаль: шифрование, расшифрование, производительность, объём криптотекста");
            Console.WriteLine("3 — Выполнить всё");
            Console.WriteLine("0 — Выход");
            Console.Write("Выбор: ");

            string? choice = Console.ReadLine();
            Console.WriteLine();

            if (choice == "0") return;

            switch (choice)
            {
                case "1":
                    BenchmarkModularPower();
                    break;
                case "2":
                    RunCryptoDemo();
                    break;
                case "3":
                    BenchmarkModularPower();
                    Console.WriteLine();
                    RunCryptoDemo();
                    break;
                default:
                    Console.WriteLine("Нет такого пункта меню.");
                    break;
            }
            Console.WriteLine();
        }
    }

    // ---------------------------------------------------------------------
    // 1. Таблица зависимости времени вычисления y = a^x mod n
    // ---------------------------------------------------------------------
    private static void BenchmarkModularPower()
    {
        int[] aValues = { 5, 17, 35 };
        int[] decimalPowers = { 3, 10, 25, 40, 55, 70, 85, 100 }; // x = 10^k
        int[] nBitLengths = { 1024, 2048 };

        List<ModPowResult> results = new();
        _ = BigInteger.ModPow(new BigInteger(5), new BigInteger(1000), new BigInteger(123456789));

        foreach (int nBits in nBitLengths)
        {
            BigInteger n = GenerateRandomBigIntegerWithBits(nBits);
            if (n.IsEven) n += 1;

            foreach (int a in aValues)
            {
                foreach (int power in decimalPowers)
                {
                    BigInteger x = BigInteger.Pow(10, power);
                    (BigInteger y, double avgMs, int repeats) = MeasureModPowAverage(a, x, n);

                    results.Add(new ModPowResult(
                        a,
                        $"10^{power}",
                        nBits,
                        avgMs,
                        repeats,
                        y.ToString()));
                        //ShortHex(y, 20)));
                }
            }
        }

        PrintModPowTable(results);
        SaveModPowCsv(results, "modpow_results.csv");
        Console.WriteLine();
        Console.WriteLine("CSV-файл сохранён: modpow_results.csv");
    }

    private static (BigInteger y, double averageMs, int repeats) MeasureModPowAverage(BigInteger a, BigInteger x, BigInteger n)
    {
        BigInteger y = BigInteger.Zero;
        int repeats = 1;
        double elapsedMs;

        while (true)
        {
            Stopwatch sw = Stopwatch.StartNew();
            for (int i = 0; i < repeats; i++)
                y = BigInteger.ModPow(a, x, n);
            sw.Stop();

            elapsedMs = sw.Elapsed.TotalMilliseconds;

            if (elapsedMs >= 30.0 || repeats >= 4096)
                break;

            repeats *= 2;
        }

        return (y, elapsedMs / repeats, repeats);
    }

    private static void PrintModPowTable(List<ModPowResult> rows)
    {
        Console.WriteLine("+-----+---------+--------+--------------+---------+-----------------------------------+");
        Console.WriteLine("| a   | x       | n, бит | время, мс    | повторы | y, hex                            |");
        Console.WriteLine("+-----+---------+--------+--------------+---------+-----------------------------------+");

        foreach (ModPowResult r in rows)
        {
            Console.WriteLine($"| {r.A,3} | {r.XLabel,-7} | {r.NBits,6} | {r.TimeMs,12:F6} | {r.Repeats,7} | {r.YShortHex[..28]+"...",-32} |");
        }

        Console.WriteLine("+-----+---------+--------+--------------+---------+-----------------------------------+");
    }

    private static void SaveModPowCsv(List<ModPowResult> rows, string fileName)
    {
        using StreamWriter writer = new(fileName, false, new UTF8Encoding(true));
        writer.WriteLine("a;x;n_bits;time_ms;repeats;y_hex_short");
        foreach (ModPowResult r in rows)
            writer.WriteLine($"{r.A};{r.XLabel};{r.NBits};{r.TimeMs:F8};{r.Repeats};{r.YShortHex}");
    }

    // ---------------------------------------------------------------------
    // 2-3. RSA и Эль-Гамаль + оценка производительности и объёма криптотекста
    // ---------------------------------------------------------------------
    private static void RunCryptoDemo()
    {
        Console.WriteLine("Введите исходный текст для шифрования.");
        Console.Write("Текст: ");
        string? input = Console.ReadLine();
        if (input is null) Console.WriteLine($"Строка пустая, используется: {DefaultRussianText}");
        string sourceText = string.IsNullOrWhiteSpace(input) ? DefaultRussianText : input.Trim();

        Console.WriteLine();
        Console.WriteLine("Генерация ключей примерно одинакового порядка.");

        (RsaKey rsa, double rsaKeyMs) = MeasureOnce(() => GenerateRsaKey(RsaBits));
        (ElGamalKey elGamal, double elGamalKeyMs) = MeasureOnce(() => GenerateElGamalKey(ElGamalBits));

        Console.WriteLine($"RSA: модуль {RsaBits} бит, генерация заняла {rsaKeyMs:F2} мс");
        Console.WriteLine($"Эль-Гамаль: модуль {ElGamalBits} бит, генерация заняла {elGamalKeyMs:F2} мс");
        Console.WriteLine();

        List<CryptoResult> results = new();

        foreach (TextEncodingMode mode in Enum.GetValues<TextEncodingMode>())
        {
            string textForMode = GetTextForMode(sourceText, mode);
            byte[] plainBytes = EncodeText(textForMode, mode);

            (string rsaCipher, double rsaEncMs, int rsaEncRepeats) = MeasureAverage(() => RsaEncrypt(plainBytes, rsa));
            (byte[] rsaPlainBytes, double rsaDecMs, int rsaDecRepeats) = MeasureAverage(() => RsaDecrypt(rsaCipher, rsa));
            string rsaDecodedText = DecodeText(rsaPlainBytes, mode);

            (string elCipher, double elEncMs, int elEncRepeats) = MeasureAverage(() => ElGamalEncrypt(plainBytes, elGamal));
            (byte[] elPlainBytes, double elDecMs, int elDecRepeats) = MeasureAverage(() => ElGamalDecrypt(elCipher, elGamal));
            string elDecodedText = DecodeText(elPlainBytes, mode);

            int rsaCipherBytes = Convert.FromBase64String(rsaCipher).Length;
            int elCipherBytes = Convert.FromBase64String(elCipher).Length;

            results.Add(new CryptoResult("RSA", RsaBits,
                mode.ToString(),
                plainBytes.Length,
                rsaCipherBytes,
                rsaCipher.Length,
                Ratio(rsaCipherBytes, plainBytes.Length),
                rsaEncMs,
                rsaDecMs,
                rsaEncRepeats,
                rsaDecRepeats,
                rsaDecodedText));

            results.Add(new CryptoResult(
                "Эль-Гамаль",
                ElGamalBits,
                mode.ToString(),
                plainBytes.Length,
                elCipherBytes,
                elCipher.Length,
                Ratio(elCipherBytes, plainBytes.Length),
                elEncMs,
                elDecMs,
                elEncRepeats,
                elDecRepeats,
                elDecodedText));

            Console.WriteLine($"[{mode}] RSA шифртекст: {Preview(rsaCipher, 110)}");
            Console.WriteLine($"[{mode}] Эль-Гамаль шифртекст: {Preview(elCipher, 110)}");
            Console.WriteLine();
        }

        PrintCryptoTable(results);
        PrintPerformanceSummary(results);
        SaveCryptoCsv(results, "crypto_results.csv");
        Console.WriteLine();
        Console.WriteLine("CSV-файл сохранён: crypto_results.csv");

        Console.WriteLine();
        Console.WriteLine("Проверка расшифрования:");
        foreach (CryptoResult r in results)
            Console.WriteLine($"{r.Algorithm}, {r.Encoding}: {r.DecryptedText}");
    }

    private static void PrintCryptoTable(List<CryptoResult> rows)
    {
        Console.WriteLine("+------------+----------+--------+--------------+--------------+-------------+----------+--------------+--------------+");
        Console.WriteLine("| алгоритм   | кодир.   | ключ   | открыто, байт| шифр,   байт | Base64, симв| рост     | шифр., мс    | расшифр., мс |");
        Console.WriteLine("+------------+----------+--------+--------------+--------------+-------------+----------+--------------+--------------+");

        foreach (CryptoResult r in rows)
        {
            Console.WriteLine($"| {r.Algorithm,-10} | {r.Encoding,-8} | {r.KeyBits,6} | {r.PlainBytes,12} | {r.CipherBytes,12} | {r.Base64Chars,11} | {r.VolumeRatio,8:F2} | {r.EncryptMs,12:F4} | {r.DecryptMs,12:F4} |");
        }

        Console.WriteLine("+------------+----------+--------+--------------+--------------+-------------+----------+--------------+--------------+");
    }

    private static void PrintPerformanceSummary(List<CryptoResult> rows)
    {
        Console.WriteLine();
        Console.WriteLine("Сравнение RSA и Эль-Гамаля при ключевой информации одного порядка:");

        foreach (TextEncodingMode mode in Enum.GetValues<TextEncodingMode>())
        {
            string encoding = mode.ToString();
            CryptoResult rsa = rows.Single(r => r.Algorithm == "RSA" && r.Encoding == encoding);
            CryptoResult el = rows.Single(r => r.Algorithm == "Эль-Гамаль" && r.Encoding == encoding);

            Console.WriteLine();
            Console.WriteLine($"[{encoding}]");
            Console.WriteLine($"RSA: шифртекст больше открытого текста в {rsa.VolumeRatio:F2} раза.");
            Console.WriteLine($"Эль-Гамаль: шифртекст больше открытого текста в {el.VolumeRatio:F2} раза.");
            Console.WriteLine($"Шифртекст Эль-Гамаля больше RSA в {Ratio(el.CipherBytes, rsa.CipherBytes):F2} раза.");
            Console.WriteLine($"Шифрование Эль-Гамаля относительно RSA: {CompareTimes(el.EncryptMs, rsa.EncryptMs)}.");
            Console.WriteLine($"Расшифрование Эль-Гамаля относительно RSA: {CompareTimes(el.DecryptMs, rsa.DecryptMs)}.");
        }
    }

    private static void SaveCryptoCsv(List<CryptoResult> rows, string fileName)
    {
        using StreamWriter writer = new(fileName, false, new UTF8Encoding(true));
        writer.WriteLine("algorithm;encoding;key_bits;plain_bytes;cipher_bytes;base64_chars;volume_ratio;encrypt_ms;decrypt_ms;encrypt_repeats;decrypt_repeats;decrypted_text");
        foreach (CryptoResult r in rows)
        {
            string safeText = r.DecryptedText.Replace(";", ",").ReplaceLineEndings(" ");
            writer.WriteLine($"{r.Algorithm};{r.Encoding};{r.KeyBits};{r.PlainBytes};{r.CipherBytes};{r.Base64Chars};{r.VolumeRatio:F4};{r.EncryptMs:F8};{r.DecryptMs:F8};{r.EncryptRepeats};{r.DecryptRepeats};{safeText}");
        }
    }

    private static double Ratio(double numerator, double denominator)
    {
        if (denominator == 0)
            return 0;

        return numerator / denominator;
    }

    private static string CompareTimes(double firstMs, double secondMs)
    {
        if (secondMs <= 0)
            return "невозможно оценить";

        if (firstMs >= secondMs)
            return $"медленнее в {firstMs / secondMs:F2} раза";

        if (firstMs <= 0)
            return "невозможно оценить";

        return $"быстрее в {secondMs / firstMs:F2} раза";
    }

    // ---------------------------------------------------------------------
    // RSA
    // ---------------------------------------------------------------------
    private static RsaKey GenerateRsaKey(int bits)
    {
        BigInteger e = 65537;

        while (true)
        {
            BigInteger p = GenerateProbablePrime(bits / 2);
            BigInteger q;
            do q = GenerateProbablePrime(bits / 2);
            while (q == p);

            BigInteger n = p * q;
            BigInteger phi = (p - 1) * (q - 1);

            if (BigInteger.GreatestCommonDivisor(e, phi) != 1)
                continue;

            BigInteger d = ModInverse(e, phi);
            return new RsaKey(n, e, d);
        }
    }

    private static string RsaEncrypt(byte[] plainBytes, RsaKey key)
    {
        int cipherBlockBytes = ByteLength(key.N);
        int plainBlockBytes = cipherBlockBytes - 2;

        using MemoryStream output = new();

        foreach (byte[] block in MakeLengthPrefixedBlocks(plainBytes, plainBlockBytes))
        {
            BigInteger m = FromBigEndian(block);
            if (m >= key.N)
                throw new InvalidOperationException("Блок открытого текста больше модуля RSA.");

            BigInteger c = BigInteger.ModPow(m, key.E, key.N);
            byte[] fixedCipherBlock = ToFixedBigEndian(c, cipherBlockBytes);
            output.Write(fixedCipherBlock);
        }

        return Convert.ToBase64String(output.ToArray());
    }

    private static byte[] RsaDecrypt(string base64CipherText, RsaKey key)
    {
        int cipherBlockBytes = ByteLength(key.N);
        byte[] cipherBytes = Convert.FromBase64String(base64CipherText);

        if (cipherBytes.Length % cipherBlockBytes != 0)
            throw new InvalidOperationException("Некорректная длина RSA-шифртекста.");

        using MemoryStream output = new();

        for (int offset = 0; offset < cipherBytes.Length; offset += cipherBlockBytes)
        {
            byte[] cBlock = cipherBytes.Skip(offset).Take(cipherBlockBytes).ToArray();
            BigInteger c = FromBigEndian(cBlock);
            BigInteger m = BigInteger.ModPow(c, key.D, key.N);
            byte[] block = m.ToByteArray(isUnsigned: true, isBigEndian: true);
            WriteLengthPrefixedBlockData(block, output);
        }

        return output.ToArray();
    }

    // ---------------------------------------------------------------------
    // ElGamal
    // ---------------------------------------------------------------------
    private static ElGamalKey GenerateElGamalKey(int bits)
    {
        BigInteger p = GenerateProbablePrime(bits);
        BigInteger g = RandomBigIntegerBetween(2, p - 2);
        BigInteger x = RandomBigIntegerBetween(2, p - 2); // закрытый ключ
        BigInteger y = BigInteger.ModPow(g, x, p);        // открытый ключ

        return new ElGamalKey(p, g, x, y);
    }

    private static string ElGamalEncrypt(byte[] plainBytes, ElGamalKey key)
    {
        int pBytes = ByteLength(key.P);
        int plainBlockBytes = pBytes - 2;

        using MemoryStream output = new();

        foreach (byte[] block in MakeLengthPrefixedBlocks(plainBytes, plainBlockBytes))
        {
            BigInteger m = FromBigEndian(block);
            if (m <= 0 || m >= key.P)
                throw new InvalidOperationException("Блок открытого текста должен находиться в диапазоне 1 < m < p.");

            BigInteger k = RandomBigIntegerBetween(2, key.P - 2);
            BigInteger c1 = BigInteger.ModPow(key.G, k, key.P);
            BigInteger s = BigInteger.ModPow(key.Y, k, key.P);
            BigInteger c2 = (m * s) % key.P;

            output.Write(ToFixedBigEndian(c1, pBytes));
            output.Write(ToFixedBigEndian(c2, pBytes));
        }

        return Convert.ToBase64String(output.ToArray());
    }

    private static byte[] ElGamalDecrypt(string base64CipherText, ElGamalKey key)
    {
        int pBytes = ByteLength(key.P);
        int pairBytes = pBytes * 2;
        byte[] cipherBytes = Convert.FromBase64String(base64CipherText);

        if (cipherBytes.Length % pairBytes != 0)
            throw new InvalidOperationException("Некорректная длина шифртекста Эль-Гамаля.");

        using MemoryStream output = new();

        for (int offset = 0; offset < cipherBytes.Length; offset += pairBytes)
        {
            byte[] c1Block = cipherBytes.Skip(offset).Take(pBytes).ToArray();
            byte[] c2Block = cipherBytes.Skip(offset + pBytes).Take(pBytes).ToArray();

            BigInteger c1 = FromBigEndian(c1Block);
            BigInteger c2 = FromBigEndian(c2Block);

            BigInteger s = BigInteger.ModPow(c1, key.X, key.P);
            BigInteger sInverse = ModInverse(s, key.P);
            BigInteger m = (c2 * sInverse) % key.P;

            byte[] block = m.ToByteArray(isUnsigned: true, isBigEndian: true);
            WriteLengthPrefixedBlockData(block, output);
        }

        return output.ToArray();
    }

    // ---------------------------------------------------------------------
    // ASCII and Base64
    // ---------------------------------------------------------------------
    private enum TextEncodingMode
    {
        ASCII,
        Base64
    }

    private static string GetTextForMode(string sourceText, TextEncodingMode mode)
    {
        if (mode == TextEncodingMode.ASCII && ContainsNonAscii(sourceText))
            return DefaultAsciiText;

        return sourceText;
    }

    private static byte[] EncodeText(string text, TextEncodingMode mode)
    {
        return mode switch
        {
            TextEncodingMode.ASCII => Encoding.ASCII.GetBytes(text),
            TextEncodingMode.Base64 => Encoding.ASCII.GetBytes(Convert.ToBase64String(Encoding.UTF8.GetBytes(text))),
            _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null)
        };
    }

    private static string DecodeText(byte[] bytes, TextEncodingMode mode)
    {
        return mode switch
        {
            TextEncodingMode.ASCII => Encoding.ASCII.GetString(bytes),
            TextEncodingMode.Base64 => Encoding.UTF8.GetString(Convert.FromBase64String(Encoding.ASCII.GetString(bytes))),
            _ => throw new ArgumentOutOfRangeException(nameof(mode), mode, null)
        };
    }

    private static bool ContainsNonAscii(string value) => value.Any(ch => ch > 127);

    // ---------------------------------------------------------------------
    // Blocks и BigInteger хелперы
    // ---------------------------------------------------------------------
    private static IEnumerable<byte[]> MakeLengthPrefixedBlocks(byte[] data, int maxPayloadBytes)
    {
        if (maxPayloadBytes <= 0 || maxPayloadBytes > 255)
            throw new ArgumentOutOfRangeException(nameof(maxPayloadBytes), "Размер блока должен быть от 1 до 255 байт.");

        for (int offset = 0; offset < data.Length; offset += maxPayloadBytes)
        {
            int count = Math.Min(maxPayloadBytes, data.Length - offset);
            byte[] block = new byte[count + 1];
            block[0] = (byte)count;
            Buffer.BlockCopy(data, offset, block, 1, count);
            yield return block;
        }
    }

    private static void WriteLengthPrefixedBlockData(byte[] block, Stream output)
    {
        if (block.Length < 1)
            throw new InvalidOperationException("Пустой блок после расшифрования.");

        int length = block[0];
        if (length < 0 || length > block.Length - 1)
            throw new InvalidOperationException("Некорректная длина блока после расшифрования.");

        output.Write(block, 1, length);
    }

    private static BigInteger FromBigEndian(byte[] bytes) =>
        new(bytes, isUnsigned: true, isBigEndian: true);

    private static byte[] ToFixedBigEndian(BigInteger value, int length)
    {
        byte[] bytes = value.ToByteArray(isUnsigned: true, isBigEndian: true);

        if (bytes.Length > length)
            throw new InvalidOperationException("Число не помещается в фиксированный блок.");

        if (bytes.Length == length)
            return bytes;

        byte[] result = new byte[length];
        Buffer.BlockCopy(bytes, 0, result, length - bytes.Length, bytes.Length);
        return result;
    }

    private static int ByteLength(BigInteger value) =>
        value.ToByteArray(isUnsigned: true, isBigEndian: true).Length;

    private static string ShortHex(BigInteger value, int maxChars)
    {
        string hex = value.ToString("X");
        if (hex.Length <= maxChars) return hex;
        return hex[..maxChars] + "...";
    }

    private static string Preview(string value, int maxChars)
    {
        if (value.Length <= maxChars) return value;
        return value[..maxChars] + "...";
    }

    // ---------------------------------------------------------------------
    // Хелперы теории чисел
    // ---------------------------------------------------------------------
    private static BigInteger GenerateProbablePrime(int bits)
    {
        while (true)
        {
            BigInteger candidate = GenerateRandomBigIntegerWithBits(bits);
            candidate |= 1;

            if (IsProbablePrime(candidate, 16))
                return candidate;
        }
    }

    private static bool IsProbablePrime(BigInteger n, int rounds)
    {
        if (n < 2) return false;

        int[] smallPrimes =
        {
            2, 3, 5, 7, 11, 13, 17, 19, 23, 29,
            31, 37, 41, 43, 47, 53, 59, 61, 67, 71
        };

        foreach (int prime in smallPrimes)
        {
            if (n == prime) return true;
            if (n % prime == 0) return false;
        }

        BigInteger d = n - 1;
        int s = 0;
        while (d.IsEven)
        {
            d /= 2;
            s++;
        }

        for (int i = 0; i < rounds; i++)
        {
            BigInteger a = RandomBigIntegerBetween(2, n - 2);
            BigInteger x = BigInteger.ModPow(a, d, n);

            if (x == 1 || x == n - 1)
                continue;

            bool passed = false;
            for (int r = 1; r < s; r++)
            {
                x = (x * x) % n;
                if (x == n - 1)
                {
                    passed = true;
                    break;
                }
            }

            if (!passed)
                return false;
        }

        return true;
    }

    private static BigInteger ModInverse(BigInteger a, BigInteger modulus)
    {
        BigInteger t = 0;
        BigInteger newT = 1;
        BigInteger r = modulus;
        BigInteger newR = a % modulus;

        while (newR != 0)
        {
            BigInteger quotient = r / newR;

            (t, newT) = (newT, t - quotient * newT);
            (r, newR) = (newR, r - quotient * newR);
        }

        if (r > 1)
            throw new InvalidOperationException("Обратного элемента не существует.");

        if (t < 0)
            t += modulus;

        return t;
    }

    private static BigInteger GenerateRandomBigIntegerWithBits(int bits)
    {
        if (bits < 2)
            throw new ArgumentOutOfRangeException(nameof(bits));

        int byteCount = (bits + 7) / 8;
        int extraBits = byteCount * 8 - bits;
        byte[] bytes = new byte[byteCount];
        Rng.GetBytes(bytes);

        bytes[0] &= (byte)(0xFF >> extraBits);          // убрать лишние старшие биты
        bytes[0] |= (byte)(1 << (7 - extraBits));       // гарантировать нужную битность
        bytes[^1] |= 1;                                 // нечётность полезна для простых чисел

        return new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
    }

    private static BigInteger RandomBigIntegerBetween(BigInteger minInclusive, BigInteger maxInclusive)
    {
        if (minInclusive > maxInclusive)
            throw new ArgumentException("minInclusive должен быть <= maxInclusive.");

        BigInteger range = maxInclusive - minInclusive + 1;
        int bits = BitLength(range);
        int byteCount = (bits + 7) / 8;
        int extraBits = byteCount * 8 - bits;
        byte[] bytes = new byte[byteCount];

        while (true)
        {
            Rng.GetBytes(bytes);
            bytes[0] &= (byte)(0xFF >> extraBits);

            BigInteger value = new(bytes, isUnsigned: true, isBigEndian: true);
            if (value < range)
                return minInclusive + value;
        }
    }

    private static int BitLength(BigInteger value)
    {
        if (value.Sign < 0)
            value = BigInteger.Abs(value);

        if (value.IsZero)
            return 0;

        byte[] bytes = value.ToByteArray(isUnsigned: true, isBigEndian: true);
        int bits = (bytes.Length - 1) * 8;
        byte first = bytes[0];

        while (first != 0)
        {
            bits++;
            first >>= 1;
        }

        return bits;
    }

    private static (T result, double milliseconds) MeasureOnce<T>(Func<T> action)
    {
        Stopwatch sw = Stopwatch.StartNew();
        T result = action();
        sw.Stop();
        return (result, sw.Elapsed.TotalMilliseconds);
    }

    private static (T result, double averageMs, int repeats) MeasureAverage<T>(Func<T> action)
    {
        T result = action();
        int repeats = 1;
        double elapsedMs;

        while (true)
        {
            Stopwatch sw = Stopwatch.StartNew();
            for (int i = 0; i < repeats; i++)
                result = action();
            sw.Stop();

            elapsedMs = sw.Elapsed.TotalMilliseconds;

            if (elapsedMs >= 30.0 || repeats >= 2048)
                break;

            repeats *= 2;
        }

        return (result, elapsedMs / repeats, repeats);
    }

    private sealed record RsaKey(BigInteger N, BigInteger E, BigInteger D);
    private sealed record ElGamalKey(BigInteger P, BigInteger G, BigInteger X, BigInteger Y);

    private sealed record ModPowResult(
        int A,
        string XLabel,
        int NBits,
        double TimeMs,
        int Repeats,
        string YShortHex);

    private sealed record CryptoResult(
        string Algorithm,
        int KeyBits,
        string Encoding,
        int PlainBytes,
        int CipherBytes,
        int Base64Chars,
        double VolumeRatio,
        double EncryptMs,
        double DecryptMs,
        int EncryptRepeats,
        int DecryptRepeats,
        string DecryptedText);
}