using System.Diagnostics;
using System.Globalization;
using System.Numerics;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;

internal static class Program
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true,
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase
    };

    public static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        Directory.CreateDirectory("keys");
        Directory.CreateDirectory("signatures");

        while (true)
        {
            Console.Clear();
            Console.WriteLine("ЭЦП: RSA / Эль-Гамаль / Шнорр");
            Console.WriteLine(new string('-', 60));
            Console.WriteLine("1. Сгенерировать ключи");
            Console.WriteLine("2. Подписать сообщение");
            Console.WriteLine("3. Проверить подпись");
            Console.WriteLine("4. Оценить время выполнения");
            Console.WriteLine("0. Выход");
            Console.WriteLine(new string('-', 60));
            Console.Write("Выберите действие: ");

            var choice = Console.ReadLine();

            try
            {
                switch (choice)
                {
                    case "1":
                        GenerateKeys();
                        break;
                    case "2":
                        SignMessage();
                        break;
                    case "3":
                        VerifySignature();
                        break;
                    case "4":
                        Benchmark();
                        break;
                    case "0":
                        return;
                    default:
                        Console.WriteLine("Неизвестная команда.");
                        break;
                }
            }
            catch (Exception ex)
            {
                Console.ForegroundColor = ConsoleColor.Red;
                Console.WriteLine("Ошибка: " + ex.Message);
                Console.ResetColor();
            }

            Console.WriteLine();
            Console.WriteLine("Нажмите Enter, чтобы продолжить...");
            Console.ReadLine();
        }
    }

    private static void GenerateKeys()
    {
        Console.Clear();
        Console.WriteLine("Генерация ключей");
        Console.WriteLine(new string('-', 60));

        var algorithm = AskAlgorithm();
        var fileName = GetFileName(algorithm);
        var prefix = ReadWithDefault("Префикс файлов ключей", Path.Combine("keys", fileName));

        Directory.CreateDirectory(Path.GetDirectoryName(prefix) ?? ".");

        var sw = Stopwatch.StartNew();

        var keys = algorithm switch
        {
            "RSA" => RsaSignature.GenerateKeys(ReadInt("Размер RSA-ключа", 2048, 2048)),
            "ELGAMAL" => ElGamalSignature.GenerateKeys(),
            "SCHNORR" => SchnorrSignature.GenerateKeys(),
            _ => throw new InvalidOperationException()
        };

        sw.Stop();

        var privatePath = prefix + ".private.json";
        var publicPath = prefix + ".public.json";

        File.WriteAllText(privatePath, keys.PrivateKeyJson, Encoding.UTF8);
        File.WriteAllText(publicPath, keys.PublicKeyJson, Encoding.UTF8);

        Console.WriteLine();
        Console.WriteLine($"Алгоритм: {GetDisplayName(algorithm)}");
        Console.WriteLine($"Закрытый ключ сохранён в файл: {privatePath}");
        Console.WriteLine($"Открытый ключ сохранён в файл: {publicPath}");
        Console.WriteLine($"Время генерации: {sw.Elapsed.TotalMilliseconds:F3} мс");

        Console.WriteLine();
        Console.WriteLine(new string('=', 60));
        Console.WriteLine("ЗАКРЫТЫЙ КЛЮЧ");
        Console.WriteLine(new string('=', 60));
        Console.WriteLine(keys.PrivateKeyJson);

        Console.WriteLine();
        Console.WriteLine(new string('=', 60));
        Console.WriteLine("ОТКРЫТЫЙ КЛЮЧ");
        Console.WriteLine(new string('=', 60));
        Console.WriteLine(keys.PublicKeyJson);
    }

    private static void SignMessage()
    {
        Console.Clear();
        Console.WriteLine("Подписание сообщения");
        Console.WriteLine(new string('-', 60));

        var algorithm = AskAlgorithm();
        var fileName = GetFileName(algorithm);

        var privateKeyPath = ReadWithDefault("Путь к закрытому ключу", Path.Combine("keys", fileName + ".private.json"));
        var message = ReadMessage();
        var signaturePath = ReadWithDefault("Путь для сохранения подписи", Path.Combine("signatures", fileName + ".signature.json"));

        Directory.CreateDirectory(Path.GetDirectoryName(signaturePath) ?? ".");

        var privateKeyJson = File.ReadAllText(privateKeyPath, Encoding.UTF8);

        var sw = Stopwatch.StartNew();
        var signedMessage = algorithm switch
        {
            "RSA" => RsaSignature.Sign(privateKeyJson, message),
            "ELGAMAL" => ElGamalSignature.Sign(privateKeyJson, message),
            "SCHNORR" => SchnorrSignature.Sign(privateKeyJson, message),
            _ => throw new InvalidOperationException()
        };
        sw.Stop();

        File.WriteAllText(signaturePath, ToJson(signedMessage), Encoding.UTF8);

        Console.WriteLine();
        Console.WriteLine($"Алгоритм: {GetDisplayName(algorithm)}");
        Console.WriteLine($"Файл подписи: {signaturePath}");
        Console.WriteLine($"Размер сообщения: {message.Length} байт");
        Console.WriteLine($"Время подписи: {sw.Elapsed.TotalMilliseconds:F3} мс");
    }

    private static void VerifySignature()
    {
        Console.Clear();
        Console.WriteLine("Проверка подписи");
        Console.WriteLine(new string('-', 60));

        var signaturePath = ReadRequired("Путь к файлу подписи");

        if (!TryReadJson(signaturePath, out SignedMessage? signedMessage) || signedMessage is null)
        {
            Console.WriteLine();
            Console.WriteLine("Результат: ПОДПИСЬ НЕВЕРНА ИЛИ ФАЙЛ ПОВРЕЖДЁН");
            return;
        }

        var fileName = GetFileName(signedMessage.Algorithm);

        var publicKeyPath = ReadWithDefault("Путь к открытому ключу", Path.Combine("keys", fileName + ".public.json"));
        var publicKeyJson = File.ReadAllText(publicKeyPath, Encoding.UTF8);

        var sw = Stopwatch.StartNew();
        var isValid = signedMessage.Algorithm switch
        {
            "RSA" => RsaSignature.Verify(publicKeyJson, signedMessage),
            "ELGAMAL" => ElGamalSignature.Verify(publicKeyJson, signedMessage),
            "SCHNORR" => SchnorrSignature.Verify(publicKeyJson, signedMessage),
            _ => false
        };
        sw.Stop();

        Console.WriteLine();
        Console.WriteLine($"Файл подписи: {signaturePath}");
        Console.WriteLine($"Алгоритм: {GetDisplayName(signedMessage.Algorithm)}");
        Console.WriteLine($"Хеш: {signedMessage.HashAlgorithm}");
        Console.WriteLine($"Дата подписи UTC: {signedMessage.SignedAtUtc:yyyy-MM-dd HH:mm:ss}");
        Console.WriteLine($"Результат: {(isValid ? "ПОДПИСЬ ВЕРНА" : "ПОДПИСЬ НЕВЕРНА")}");
        Console.WriteLine($"Время проверки: {sw.Elapsed.TotalMilliseconds:F3} мс");
    }

    private static void Benchmark()
    {
        Console.Clear();
        Console.WriteLine("Оценка времени выполнения");
        Console.WriteLine(new string('-', 60));

        var iterations = ReadInt("Количество итераций", 30, 1);
        var messageSize = ReadInt("Размер сообщения в байтах", 4096, 1);
        var message = RandomNumberGenerator.GetBytes(messageSize);

        Console.WriteLine();
        Console.WriteLine("Алгоритм       Параметры                         KeyGen, мс     Sign, мс     Verify, мс");
        Console.WriteLine(new string('-', 95));

        RunBenchmark("RSA", "RSA (2048), SHA-256", iterations, message, () => RsaSignature.GenerateKeys(2048), RsaSignature.Sign, RsaSignature.Verify);
        RunBenchmark("ELGAMAL", "p=2048 бит, SHA-256", iterations, message, ElGamalSignature.GenerateKeys, ElGamalSignature.Sign, ElGamalSignature.Verify);
        RunBenchmark("SCHNORR", "p=2048 бит, q=(p-1)/2", iterations, message, SchnorrSignature.GenerateKeys, SchnorrSignature.Sign, SchnorrSignature.Verify);
    }

    private static void RunBenchmark(string name, string parameters, int iterations, byte[] message, Func<KeyPair> generateKeys, Func<string, byte[], SignedMessage> sign, Func<string, SignedMessage, bool> verify)
    {
        var warmKeys = generateKeys();
        var warmSignature = sign(warmKeys.PrivateKeyJson, message);
        _ = verify(warmKeys.PublicKeyJson, warmSignature);

        var keyIterations = name == "RSA" ? Math.Min(5, iterations) : iterations;
        var keyGenMs = AverageMilliseconds(keyIterations, () => _ = generateKeys());
        var keys = generateKeys();

        var signMs = AverageMilliseconds(iterations, () =>
        {
            _ = sign(keys.PrivateKeyJson, message);
        });

        var signedMessage = sign(keys.PrivateKeyJson, message);

        var verifyMs = AverageMilliseconds(iterations, () =>
        {
            if (!verify(keys.PublicKeyJson, signedMessage))
            {
                throw new CryptographicException("Контрольная проверка не прошла.");
            }
        });

        Console.WriteLine($"{name,-14} {parameters,-32} {keyGenMs,10:F3} {signMs,12:F3} {verifyMs,13:F3}");
    }

    private static double AverageMilliseconds(int count, Action action)
    {
        var sw = Stopwatch.StartNew();

        for (var i = 0; i < count; i++)
        {
            action();
        }

        sw.Stop();
        return sw.Elapsed.TotalMilliseconds / count;
    }

    private static string AskAlgorithm()
    {
        Console.WriteLine("Алгоритм:");
        Console.WriteLine("1. RSA");
        Console.WriteLine("2. Эль-Гамаль");
        Console.WriteLine("3. Шнорр");
        Console.Write("Выберите алгоритм: ");

        return Console.ReadLine()?.Trim() switch
        {
            "1" => "RSA",
            "2" => "ELGAMAL",
            "3" => "SCHNORR",
            _ => throw new ArgumentException("Нужно выбрать 1, 2 или 3.")
        };
    }

    private static byte[] ReadMessage()
    {
        //Console.WriteLine();
        //Console.WriteLine("Источник сообщения:");
        //Console.WriteLine("1. Ввести текст");
        //Console.WriteLine("2. Загрузить из файла");
        //Console.Write("Выберите вариант: ");

        //var choice = Console.ReadLine();

        //if (choice == "2")
        //{
        //    var path = ReadRequired("Путь к файлу сообщения");
        //    return File.ReadAllBytes(path);
        //}

        Console.Write("Введите сообщение: ");
        return Encoding.UTF8.GetBytes(Console.ReadLine() ?? string.Empty);
    }

    private static string ReadRequired(string prompt)
    {
        while (true)
        {
            Console.Write($"{prompt}: ");
            var value = Console.ReadLine();

            if (!string.IsNullOrWhiteSpace(value))
            {
                return value.Trim();
            }

            Console.WriteLine("Значение не может быть пустым.");
        }
    }

    private static string ReadWithDefault(string prompt, string defaultValue)
    {
        Console.Write($"{prompt} [{defaultValue}]: ");
        var value = Console.ReadLine();
        return string.IsNullOrWhiteSpace(value) ? defaultValue : value.Trim();
    }

    private static int ReadInt(string prompt, int defaultValue, int minValue)
    {
        while (true)
        {
            Console.Write($"{prompt} [{defaultValue}]: ");
            var value = Console.ReadLine();

            if (string.IsNullOrWhiteSpace(value))
            {
                return defaultValue;
            }

            if (int.TryParse(value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var result) &&
                result >= minValue)
            {
                return result;
            }

            Console.WriteLine($"Введите целое число не меньше {minValue}.");
        }
    }

    private static string GetFileName(string algorithm)
    {
        return algorithm switch
        {
            "RSA" => "rsa",
            "ELGAMAL" => "elgamal",
            "SCHNORR" => "schnorr",
            _ => "unknown"
        };
    }

    private static string GetDisplayName(string algorithm)
    {
        return algorithm switch
        {
            "RSA" => "RSA",
            "ELGAMAL" => "Эль-Гамаль",
            "SCHNORR" => "Шнорр",
            _ => algorithm
        };
    }

    private static string ToJson<T>(T value) => JsonSerializer.Serialize(value, JsonOptions);
    private static T FromJson<T>(string json) => JsonSerializer.Deserialize<T>(json, JsonOptions) ?? throw new InvalidOperationException("JSON не прочитан.");
    

    private static bool TryReadJson<T>(string path, out T? value)
    {
        try
        {
            value = FromJson<T>(File.ReadAllText(path, Encoding.UTF8));
            return true;
        }
        catch
        {
            value = default;
            return false;
        }
    }

    public sealed record KeyPair(string PrivateKeyJson, string PublicKeyJson);
    public sealed record SignedMessage(string Algorithm, string HashAlgorithm, string MessageBase64, string SignatureJson, DateTime SignedAtUtc);

    public sealed record RsaPrivateKey(string Algorithm, int KeySizeBits, string PrivateKeyBase64, string PublicKeyBase64);
    public sealed record RsaPublicKey(string Algorithm, int KeySizeBits, string PublicKeyBase64);
    public sealed record RsaSignatureData(string SignatureBase64);

    public sealed record ElGamalPrivateKey(string Algorithm, string P, string G, string X, string Y);
    public sealed record ElGamalPublicKey(string Algorithm, string P, string G, string Y);
    public sealed record ElGamalSignatureData(string R, string S);

    public sealed record SchnorrPrivateKey(string Algorithm, string P, string Q, string G, string X, string Y);
    public sealed record SchnorrPublicKey(string Algorithm, string P, string Q, string G, string Y);
    public sealed record SchnorrSignatureData(string E, string S);

    private static class RsaSignature
    {
        public static KeyPair GenerateKeys(int bits)
        {
            if (bits < 2048) throw new ArgumentException("RSA-ключ должен быть минимум 2048 бит.");

            using var rsa = RSA.Create(bits);

            var privateKey = new RsaPrivateKey(
                "RSA",
                bits,
                Convert.ToBase64String(rsa.ExportPkcs8PrivateKey()),
                Convert.ToBase64String(rsa.ExportSubjectPublicKeyInfo()));

            var publicKey = new RsaPublicKey(
                "RSA",
                bits,
                privateKey.PublicKeyBase64);

            return new KeyPair(ToJson(privateKey), ToJson(publicKey));
        }

        public static SignedMessage Sign(string privateKeyJson, byte[] message)
        {
            var key = FromJson<RsaPrivateKey>(privateKeyJson);

            using var rsa = RSA.Create();
            rsa.ImportPkcs8PrivateKey(Convert.FromBase64String(key.PrivateKeyBase64), out _);

            var signature = rsa.SignData(
                message,
                HashAlgorithmName.SHA256,
                RSASignaturePadding.Pss);

            return new SignedMessage(
                "RSA",
                "SHA-256",
                Convert.ToBase64String(message),
                ToJson(new RsaSignatureData(Convert.ToBase64String(signature))),
                DateTime.UtcNow);
        }

        public static bool Verify(string publicKeyJson, SignedMessage signedMessage)
        {
            try
            {
                var key = FromJson<RsaPublicKey>(publicKeyJson);
                var signature = FromJson<RsaSignatureData>(signedMessage.SignatureJson);
                var message = Convert.FromBase64String(signedMessage.MessageBase64);

                using var rsa = RSA.Create();
                rsa.ImportSubjectPublicKeyInfo(Convert.FromBase64String(key.PublicKeyBase64), out _);

                return rsa.VerifyData(
                    message,
                    Convert.FromBase64String(signature.SignatureBase64),
                    HashAlgorithmName.SHA256,
                    RSASignaturePadding.Pss);
            }
            catch
            {
                return false;
            }
        }
    }

    private static class ElGamalSignature
    {
        public static KeyPair GenerateKeys()
        {
            var p = DomainParameters.P;
            var g = DomainParameters.G;

            var x = CryptoMath.RandomBelow(p - 2) + 1;
            var y = BigInteger.ModPow(g, x, p);

            var privateKey = new ElGamalPrivateKey(
                "ELGAMAL",
                CryptoMath.Encode(p),
                CryptoMath.Encode(g),
                CryptoMath.Encode(x),
                CryptoMath.Encode(y));

            var publicKey = new ElGamalPublicKey(
                "ELGAMAL",
                CryptoMath.Encode(p),
                CryptoMath.Encode(g),
                CryptoMath.Encode(y));

            return new KeyPair(ToJson(privateKey), ToJson(publicKey));
        }

        public static SignedMessage Sign(string privateKeyJson, byte[] message)
        {
            var key = FromJson<ElGamalPrivateKey>(privateKeyJson);

            var p = CryptoMath.Decode(key.P);
            var g = CryptoMath.Decode(key.G);
            var x = CryptoMath.Decode(key.X);

            var modulus = p - 1;
            var hash = CryptoMath.HashToInteger(message, modulus);

            BigInteger r;
            BigInteger s;

            do
            {
                var k = CryptoMath.RandomCoprime(modulus);
                var kInverse = CryptoMath.ModInverse(k, modulus);

                r = BigInteger.ModPow(g, k, p);
                s = CryptoMath.Mod(kInverse * (hash - x * r), modulus);
            }
            while (s.IsZero);

            var signature = new ElGamalSignatureData(
                CryptoMath.Encode(r),
                CryptoMath.Encode(s));

            return new SignedMessage(
                "ELGAMAL",
                "SHA-256",
                Convert.ToBase64String(message),
                ToJson(signature),
                DateTime.UtcNow);
        }

        public static bool Verify(string publicKeyJson, SignedMessage signedMessage)
        {
            try
            {
                var key = FromJson<ElGamalPublicKey>(publicKeyJson);
                var signature = FromJson<ElGamalSignatureData>(signedMessage.SignatureJson);
                var message = Convert.FromBase64String(signedMessage.MessageBase64);

                var p = CryptoMath.Decode(key.P);
                var g = CryptoMath.Decode(key.G);
                var y = CryptoMath.Decode(key.Y);
                var r = CryptoMath.Decode(signature.R);
                var s = CryptoMath.Decode(signature.S);

                if (r <= 0 || r >= p)
                {
                    return false;
                }

                if (s <= 0 || s >= p - 1)
                {
                    return false;
                }

                var hash = CryptoMath.HashToInteger(message, p - 1);

                var left = BigInteger.ModPow(g, hash, p);
                var right = CryptoMath.Mod(
                    BigInteger.ModPow(y, r, p) * BigInteger.ModPow(r, s, p),
                    p);

                return left == right;
            }
            catch
            {
                return false;
            }
        }
    }

    private static class SchnorrSignature
    {
        public static KeyPair GenerateKeys()
        {
            var p = DomainParameters.P;
            var q = DomainParameters.Q;
            var g = DomainParameters.G;

            var x = CryptoMath.RandomBelow(q - 1) + 1;
            var y = BigInteger.ModPow(g, x, p);

            var privateKey = new SchnorrPrivateKey(
                "SCHNORR",
                CryptoMath.Encode(p),
                CryptoMath.Encode(q),
                CryptoMath.Encode(g),
                CryptoMath.Encode(x),
                CryptoMath.Encode(y));

            var publicKey = new SchnorrPublicKey(
                "SCHNORR",
                CryptoMath.Encode(p),
                CryptoMath.Encode(q),
                CryptoMath.Encode(g),
                CryptoMath.Encode(y));

            return new KeyPair(ToJson(privateKey), ToJson(publicKey));
        }

        public static SignedMessage Sign(string privateKeyJson, byte[] message)
        {
            var key = FromJson<SchnorrPrivateKey>(privateKeyJson);

            var p = CryptoMath.Decode(key.P);
            var q = CryptoMath.Decode(key.Q);
            var g = CryptoMath.Decode(key.G);
            var x = CryptoMath.Decode(key.X);

            var k = CryptoMath.RandomBelow(q - 1) + 1;
            var r = BigInteger.ModPow(g, k, p);

            var e = CryptoMath.HashToInteger(
                CryptoMath.Concat(CryptoMath.ToFixedBytes(r, CryptoMath.ByteLength(p)), message),
                q);

            var s = CryptoMath.Mod(k + x * e, q);

            var signature = new SchnorrSignatureData(
                CryptoMath.Encode(e),
                CryptoMath.Encode(s));

            return new SignedMessage(
                "SCHNORR",
                "SHA-256",
                Convert.ToBase64String(message),
                ToJson(signature),
                DateTime.UtcNow);
        }

        public static bool Verify(string publicKeyJson, SignedMessage signedMessage)
        {
            try
            {
                var key = FromJson<SchnorrPublicKey>(publicKeyJson);
                var signature = FromJson<SchnorrSignatureData>(signedMessage.SignatureJson);
                var message = Convert.FromBase64String(signedMessage.MessageBase64);

                var p = CryptoMath.Decode(key.P);
                var q = CryptoMath.Decode(key.Q);
                var g = CryptoMath.Decode(key.G);
                var y = CryptoMath.Decode(key.Y);
                var e = CryptoMath.Decode(signature.E);
                var s = CryptoMath.Decode(signature.S);

                if (e < 0 || e >= q)
                {
                    return false;
                }

                if (s < 0 || s >= q)
                {
                    return false;
                }

                var yInversePower = BigInteger.ModPow(y, CryptoMath.Mod(-e, q), p);

                var r = CryptoMath.Mod(
                    BigInteger.ModPow(g, s, p) * yInversePower,
                    p);

                var e2 = CryptoMath.HashToInteger(
                    CryptoMath.Concat(CryptoMath.ToFixedBytes(r, CryptoMath.ByteLength(p)), message),
                    q);

                return e == e2;
            }
            catch
            {
                return false;
            }
        }
    }

    private static class DomainParameters
    {
        private const string PrimeHex =
            "FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD1" +
            "29024E088A67CC74020BBEA63B139B22514A08798E3404DD" +
            "EF9519B3CD3A431B302B0A6DF25F14374FE1356D6D51C245" +
            "E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B7ED" +
            "EE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3D" +
            "C2007CB8A163BF0598DA48361C55D39A69163FA8FD24CF5F" +
            "83655D23DCA3AD961C62F356208552BB9ED529077096966D" +
            "670C354E4ABC9804F1746C08CA18217C32905E462E36CE3B" +
            "E39E772C180E86039B2783A2EC07A28FB5C55DF06F4C52C9" +
            "DE2BCBF6955817183995497CEA956AE515D2261898FA0510" +
            "15728E5A8AACAA68FFFFFFFFFFFFFFFF";

        public static readonly BigInteger P =
            BigInteger.Parse("00" + PrimeHex, NumberStyles.HexNumber);

        public static readonly BigInteger Q = (P - 1) / 2;

        public static readonly BigInteger G = new(2);
    }

    private static class CryptoMath
    {
        public static string Encode(BigInteger value)
        {
            return Convert.ToBase64String(value.ToByteArray(true, true));
        }

        public static BigInteger Decode(string value)
        {
            return new BigInteger(Convert.FromBase64String(value), true, true);
        }

        public static BigInteger Mod(BigInteger value, BigInteger modulus)
        {
            var result = value % modulus;
            return result.Sign < 0 ? result + modulus : result;
        }

        public static BigInteger HashToInteger(byte[] data, BigInteger modulus)
        {
            var hash = SHA256.HashData(data);
            return Mod(new BigInteger(hash, true, true), modulus);
        }

        public static BigInteger RandomBelow(BigInteger maxExclusive)
        {
            if (maxExclusive <= 0)
            {
                throw new ArgumentOutOfRangeException(nameof(maxExclusive));
            }

            var bytes = maxExclusive.ToByteArray(true, true);
            BigInteger value;

            do
            {
                RandomNumberGenerator.Fill(bytes);
                value = new BigInteger(bytes, true, true);
            }
            while (value >= maxExclusive);

            return value;
        }

        public static BigInteger RandomCoprime(BigInteger modulus)
        {
            BigInteger value;

            do
            {
                value = RandomBelow(modulus - 1) + 1;
            }
            while (BigInteger.GreatestCommonDivisor(value, modulus) != 1);

            return value;
        }

        public static BigInteger ModInverse(BigInteger value, BigInteger modulus)
        {
            var t = BigInteger.Zero;
            var newT = BigInteger.One;
            var r = modulus;
            var newR = Mod(value, modulus);

            while (!newR.IsZero)
            {
                var quotient = r / newR;

                (t, newT) = (newT, t - quotient * newT);
                (r, newR) = (newR, r - quotient * newR);
            }

            if (r > 1)
            {
                throw new ArithmeticException("Обратный элемент не существует.");
            }

            return Mod(t, modulus);
        }

        public static int ByteLength(BigInteger value)
        {
            return value.ToByteArray(true, true).Length;
        }

        public static byte[] ToFixedBytes(BigInteger value, int length)
        {
            var source = value.ToByteArray(true, true);

            if (source.Length == length)
            {
                return source;
            }

            if (source.Length > length)
            {
                return source[^length..];
            }

            var result = new byte[length];
            Buffer.BlockCopy(source, 0, result, length - source.Length, source.Length);
            return result;
        }

        public static byte[] Concat(byte[] a, byte[] b)
        {
            var result = new byte[a.Length + b.Length];
            Buffer.BlockCopy(a, 0, result, 0, a.Length);
            Buffer.BlockCopy(b, 0, result, a.Length, b.Length);
            return result;
        }
    }
}