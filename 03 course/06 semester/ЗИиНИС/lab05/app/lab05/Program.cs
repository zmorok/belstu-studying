using System.IO;
using System.IO.Compression;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;

namespace lab05;

public class Program
{
    public static string str1 = "Zhuk";
    public static string str2 = "Dmitry";
    
    public static void Main()
    {

        //string original = File.ReadAllText("big.txt");
        string original = "This is veryy secret data.";


        while (true)
        {
            Console.Clear();
            Console.WriteLine("===== МЕНЮ =====");
            Console.WriteLine("1 - Обычное шифрование/расшифрование");
            Console.WriteLine("2 - Анализ лавинного эффекта");
            Console.WriteLine("3 - Анализ слабых и полуслабых ключей");
            Console.WriteLine("4 - Оценка степени сжатия открытого и зашифрованного текста");
            Console.WriteLine("0 - Выход");
            Console.Write("Выберите пункт: ");

            string? choice = Console.ReadLine();

            switch (choice)
            {
                case "1":
                    RunEncryption(original, str1, str2);
                    Console.WriteLine("Нажмите, чтобы продолжить...");
                    Console.ReadKey();
                    break;

                case "2":
                    RunAvalanche(original, str1, str2);
                    Console.WriteLine("Нажмите, чтобы продолжить...");
                    Console.ReadKey();
                    break;

                case "3":
                    RunWeakKeysAnalysis(original, str1, str2);
                    Console.WriteLine("Нажмите, чтобы продолжить...");
                    Console.ReadKey();
                    break;

                case "4":
                    RunCompressionAnalysis(original, str1, str2);
                    Console.WriteLine("Нажмите, чтобы продолжить...");
                    Console.ReadKey();
                    break;

                case "0":
                    Console.WriteLine("Выход из программы.");
                    return;

                default:
                    Console.WriteLine("Некорректный пункт меню.");
                    Console.WriteLine("Нажмите, чтобы продолжить...");
                    Console.ReadKey();
                    break;
            }
        }
    }

    public static void RunEncryption(string original, string str1, string str2)
    {
        byte[] key1 = GetKeyFromHash(str1);
        byte[] key2 = GetKeyFromHash(str2);

        Stopwatch sw = new Stopwatch();

        sw.Start();
        byte[] encrypted = Encrypt3DES(original, key1, key2);
        sw.Stop();
        double encryptionTime = sw.Elapsed.TotalMilliseconds / 1000.0;

        sw.Restart();
        string decrypted = Decrypt3DES(encrypted, key1, key2);
        sw.Stop();
        double decryptionTime = sw.Elapsed.TotalMilliseconds / 1000.0;

        Console.WriteLine();
        Console.WriteLine("===== ОБЫЧНОЕ ШИФРОВАНИЕ/РАСШИФРОВАНИЕ =====");
        Console.WriteLine("Время шифрования:\t" + encryptionTime + " с.");
        Console.WriteLine("Время расшифрования:\t" + decryptionTime + " с.");

        Console.WriteLine("Исходный текст\t: " + original);
        Console.WriteLine("Ключ 1 (строка)\t: " + str1);
        Console.WriteLine("Ключ 1 (байты)\t: " + BitConverter.ToString(key1).Replace("-", " "));
        Console.WriteLine("Ключ 2 (строка)\t: " + str2);
        Console.WriteLine("Ключ 2 (байты)\t: " + BitConverter.ToString(key2).Replace("-", " "));
        Console.WriteLine("Шифр\t\t: " + BitConverter.ToString(encrypted).Replace("-", " "));
        Console.WriteLine("Расшифр\t\t: " + decrypted);
    }

    public static void RunAvalanche(string original, string str1, string str2)
    {
        Console.WriteLine();
        Console.WriteLine("===== АНАЛИЗ ЛАВИННОГО ЭФФЕКТА =====");
        Console.WriteLine("Пошаговый анализ лавинного эффекта для ключа 1:");
        AvalancheEffect(original, str1, str2, true);

        Console.WriteLine();
        Console.WriteLine("Пошаговый анализ лавинного эффекта для ключа 2:");
        AvalancheEffect(original, str1, str2, false);
    }

    static byte[] GetKeyFromHash(string input)
    {
        using MD5 md5 = MD5.Create();
        byte[] hash = md5.ComputeHash(Encoding.UTF8.GetBytes(input));

        byte[] key = new byte[8];
        Array.Copy(hash, key, 8);

        return key;
    }

    public static byte[] Encrypt3DES(string original, byte[] key1, byte[] key2)
    {
        byte[] data = Encoding.UTF8.GetBytes(original);

        data = Pad(data);
        data = Encrypt(data, key1);
        data = Decrypt(data, key2);
        data = Encrypt(data, key1);

        return data;
    }

    public static string Decrypt3DES(byte[] cipher, byte[] key1, byte[] key2)
    {
        byte[] data = cipher;

        data = Decrypt(data, key1);
        data = Encrypt(data, key2);
        data = Decrypt(data, key1);
        data = Unpad(data);

        return Encoding.UTF8.GetString(data);
    }

    public static byte[] Encrypt(byte[] data, byte[] key)
    {
        using DES des = DES.Create();
        des.Key = key;
        des.Mode = CipherMode.ECB;
        des.Padding = PaddingMode.None;

        using ICryptoTransform encryptor = des.CreateEncryptor();
        return encryptor.TransformFinalBlock(data, 0, data.Length);
    }

    public static byte[] Decrypt(byte[] data, byte[] key)
    {
        using DES des = DES.Create();
        des.Key = key;
        des.Mode = CipherMode.ECB;
        des.Padding = PaddingMode.None;

        using ICryptoTransform decryptor = des.CreateDecryptor();
        return decryptor.TransformFinalBlock(data, 0, data.Length);
    }

    public static byte[] Pad(byte[] data)
    {
        int paddingLen = 8 - (data.Length % 8);
        if (paddingLen == 0)
            paddingLen = 8;

        byte[] result = new byte[data.Length + paddingLen];
        Array.Copy(data, result, data.Length);

        for (int i = data.Length; i < result.Length; i++)
            result[i] = (byte)paddingLen;

        return result;
    }

    public static byte[] Unpad(byte[] data)
    {
        int paddingLen = data[^1];

        if (paddingLen < 1 || paddingLen > 8 || paddingLen > data.Length)
            throw new ArgumentException("Некорректное дополнение.");

        for (int i = data.Length - paddingLen; i < data.Length; i++)
        {
            if (data[i] != paddingLen)
                throw new ArgumentException("Некорректное дополнение.");
        }

        byte[] result = new byte[data.Length - paddingLen];
        Array.Copy(data, result, result.Length);
        return result;
    }

    public static void AvalancheEffect(string original, string str1, string str2, bool changeFirstKey)
    {
        byte[] key1 = GetKeyFromHash(str1);
        byte[] key2 = GetKeyFromHash(str2);

        byte[] baseEncrypted = Encrypt3DES(original, key1, key2);

        string sourceKey = changeFirstKey ? str1 : str2;

        for (int i = 0; i < sourceKey.Length; i++)
        {
            string changedKeyWord = ChangeOneCharacter(sourceKey, i);

            byte[] testKey1 = changeFirstKey ? GetKeyFromHash(changedKeyWord) : GetKeyFromHash(str1);
            byte[] testKey2 = changeFirstKey ? GetKeyFromHash(str2) : GetKeyFromHash(changedKeyWord);

            byte[] changedEncrypted = Encrypt3DES(original, testKey1, testKey2);

            int changedBytes = CountDifferentBytes(baseEncrypted, changedEncrypted);
            int changedHexSymbols = CountDifferentHexSymbols(baseEncrypted, changedEncrypted);

            Console.WriteLine($"Шаг {i + 1}:");
            Console.WriteLine($"Исходный ключ       : {(changeFirstKey ? str1 : str2)}");
            Console.WriteLine($"Изменённый ключ     : {changedKeyWord}");
            Console.WriteLine($"Базовый шифртекст   : {BitConverter.ToString(baseEncrypted).Replace("-", " ")}");
            Console.WriteLine($"Новый шифртекст     : {BitConverter.ToString(changedEncrypted).Replace("-", " ")}");
            Console.WriteLine($"Изменилось байт     : {changedBytes} из {baseEncrypted.Length}");
            Console.WriteLine($"Изменилось hex-симв.: {changedHexSymbols}");
            Console.WriteLine(new string('-', 70));
        }
    }

    public static string ChangeOneCharacter(string text, int index)
    {
        char[] chars = text.ToCharArray();

        if (chars[index] == 'Z') chars[index] = 'A';
        else if (chars[index] == 'z') chars[index] = 'a';
        else if (chars[index] == '9') chars[index] = '0';
        else chars[index] = (char)(chars[index] + 1);

        return new string(chars);
    }

    public static int CountDifferentBytes(byte[] a, byte[] b)
    {
        int minLength = Math.Min(a.Length, b.Length);
        int count = 0;

        for (int i = 0; i < minLength; i++)
        {
            if (a[i] != b[i])
                count++;
        }

        count += Math.Abs(a.Length - b.Length);
        return count;
    }

    public static int CountDifferentHexSymbols(byte[] a, byte[] b)
    {
        string hexA = BitConverter.ToString(a).Replace("-", "");
        string hexB = BitConverter.ToString(b).Replace("-", "");

        int minLength = Math.Min(hexA.Length, hexB.Length);
        int count = 0;

        for (int i = 0; i < minLength; i++)
        {
            if (hexA[i] != hexB[i])
                count++;
        }

        count += Math.Abs(hexA.Length - hexB.Length);
        return count;
    }

    // анализ слабых ключей
    public static void RunWeakKeysAnalysis(string original, string str1, string str2)
    {
        Console.WriteLine();
        Console.WriteLine("===== АНАЛИЗ СЛАБЫХ И ПОЛУСЛАБЫХ КЛЮЧЕЙ =====");

        Console.WriteLine("Анализ при замене key1:");
        AnalyzeWeakKeys(original, str1, str2, true);

        Console.WriteLine();
        Console.WriteLine("Анализ при замене key2:");
        AnalyzeWeakKeys(original, str1, str2, false);
                
    }

    public static void AnalyzeWeakKeys(string original, string str1, string str2, bool replaceFirstKey)
    {
        byte[] key1 = GetKeyFromHash(str1);
        byte[] key2 = GetKeyFromHash(str2);

        byte[] baseEncrypted;

        try
        {
            baseEncrypted = Encrypt3DES(original, key1, key2);
        }
        catch (Exception ex)
        {
            Console.WriteLine("Ошибка при базовом шифровании: " + ex.Message);
            return;
        }

        Console.WriteLine("Базовый key1       : " + BitConverter.ToString(key1).Replace("-", " "));
        Console.WriteLine("Базовый key2       : " + BitConverter.ToString(key2).Replace("-", " "));
        Console.WriteLine("Базовый шифртекст  : " + BitConverter.ToString(baseEncrypted).Replace("-", " "));
        Console.WriteLine(new string('-', 70));

        var testKeys = GetWeakAndSemiWeakKeys();

        for (int i = 0; i < testKeys.Length; i++)
        {
            byte[] testKey = testKeys[i];
            byte[] lkey1 = replaceFirstKey ? testKey : key1;
            byte[] lkey2 = replaceFirstKey ? key2 : testKey;

            try
            {
                byte[] encrypted = Encrypt3DES(original, lkey1, lkey2);

                int changedBytes = CountDifferentBytes(baseEncrypted, encrypted);
                int changedHexSymbols = CountDifferentHexSymbols(baseEncrypted, encrypted);

                int avalancheBytes = AnalyzeAvalancheForConcreteKeys(original, lkey1, lkey2, replaceFirstKey);

                Console.WriteLine($"Тест #{i + 1}");
                Console.WriteLine($"Тип ключа          : {(i < 4 ? "слабый" : "полуслабый")}");
                Console.WriteLine($"Подставлен в       : {(replaceFirstKey ? "key1" : "key2")}");
                Console.WriteLine($"Тестовый ключ      : {BitConverter.ToString(testKey).Replace("-", " ")}");
                Console.WriteLine($"Шифртекст          : {BitConverter.ToString(encrypted).Replace("-", " ")}");
                Console.WriteLine($"Изменилось байт    : {changedBytes} из {baseEncrypted.Length}");
                Console.WriteLine($"Изменилось hex-симв: {changedHexSymbols}");
                Console.WriteLine($"Лавинный эффект*   : {avalancheBytes} изменённых байт");
                Console.WriteLine(new string('-', 70));
            }
            catch (CryptographicException ex)
            {
                Console.WriteLine($"Тест #{i + 1}");
                Console.WriteLine($"Тип ключа          : {(i < 4 ? "слабый" : "полуслабый")}");
                Console.WriteLine($"Подставлен в       : {(replaceFirstKey ? "key1" : "key2")}");
                Console.WriteLine($"Тестовый ключ      : {BitConverter.ToString(testKey).Replace("-", " ")}");
                Console.WriteLine("Результат          : ключ отклонён платформой");
                Console.WriteLine("Сообщение          : " + ex.Message);
                Console.WriteLine(new string('-', 70));
            }
        }

    }

    public static byte[][] GetWeakAndSemiWeakKeys()
    {
        return
        [
            // Слабые ключи DES
            [ 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01 ],
            [ 0x1F, 0x1F, 0x1F, 0x1F, 0x0E, 0x0E, 0x0E, 0x0E ],
            [ 0xE0, 0xE0, 0xE0, 0xE0, 0xF1, 0xF1, 0xF1, 0xF1 ],
            [ 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE, 0xFE ],

            // Полуслабые ключи DES
            [ 0x01, 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01, 0xFE ],
            [ 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01 ],

            [ 0x1F, 0xE0, 0x1F, 0xE0, 0x0E, 0xF1, 0x0E, 0xF1 ],
            [ 0xE0, 0x1F, 0xE0, 0x1F, 0xF1, 0x0E, 0xF1, 0x0E ],

            [ 0x01, 0xE0, 0x01, 0xE0, 0x01, 0xF1, 0x01, 0xF1 ],
            [ 0xE0, 0x01, 0xE0, 0x01, 0xF1, 0x01, 0xF1, 0x01 ],

            [ 0x1F, 0xFE, 0x1F, 0xFE, 0x0E, 0xFE, 0x0E, 0xFE ],
            [ 0xFE, 0x1F, 0xFE, 0x1F, 0xFE, 0x0E, 0xFE, 0x0E ],

            [ 0x01, 0x1F, 0x01, 0x1F, 0x01, 0x0E, 0x01, 0x0E ],
            [ 0x1F, 0x01, 0x1F, 0x01, 0x0E, 0x01, 0x0E, 0x01 ],

            [ 0xE0, 0xFE, 0xE0, 0xFE, 0xF1, 0xFE, 0xF1, 0xFE ],
            [ 0xFE, 0xE0, 0xFE, 0xE0, 0xFE, 0xF1, 0xFE, 0xF1 ]
        ];
    }

    public static int AnalyzeAvalancheForConcreteKeys(string original, byte[] key1, byte[] key2, bool changedFirstKey)
    {
        byte[] baseEncrypted = Encrypt3DES(original, key1, key2);

        string baseWord = changedFirstKey ? str1 : str2;
        int totalChangedBytes = 0;

        for (int i = 0; i < baseWord.Length; i++)
        {
            string changedWord = ChangeOneCharacter(baseWord, i);

            byte[] testKey1 = changedFirstKey ? GetKeyFromHash(changedWord) : key1;
            byte[] testKey2 = changedFirstKey ? key2 : GetKeyFromHash(changedWord);

            try
            {
                byte[] changedEncrypted = Encrypt3DES(original, testKey1, testKey2);
                totalChangedBytes += CountDifferentBytes(baseEncrypted, changedEncrypted);
            }
            catch
            {
                Console.WriteLine($"Ключ '{changedWord}' не применился.");
                // если ключ не принимается, просто пропуск
            }
        }

        return totalChangedBytes;
    }

    // оценка сжатия
    public static void RunCompressionAnalysis(string original, string str1, string str2)
    {
        byte[] key1 = GetKeyFromHash(str1);
        byte[] key2 = GetKeyFromHash(str2);

        byte[] originalBytes = Encoding.UTF8.GetBytes(original);
        byte[] encryptedBytes = Encrypt3DES(original, key1, key2);

        byte[] compressedOriginal = CompressData(originalBytes);
        byte[] compressedEncrypted = CompressData(encryptedBytes);

        Console.WriteLine();
        Console.WriteLine("===== АНАЛИЗ СЖАТИЯ =====");
        Console.WriteLine($"Исходный текст              : {original}");
        Console.WriteLine($"Размер открытого текста     : {originalBytes.Length} байт");
        Console.WriteLine($"Размер шифртекста           : {encryptedBytes.Length} байт");
        Console.WriteLine($"Размер сжатого открытого    : {compressedOriginal.Length} байт");
        Console.WriteLine($"Размер сжатого шифртекста   : {compressedEncrypted.Length} байт");

        double openRatio = GetCompressionRatio(originalBytes.Length, compressedOriginal.Length);
        double encryptedRatio = GetCompressionRatio(encryptedBytes.Length, compressedEncrypted.Length);

        Console.WriteLine($"Степень сжатия открытого    : {openRatio:F2}%");
        Console.WriteLine($"Степень сжатия шифртекста   : {encryptedRatio:F2}%");
    }

    public static byte[] CompressData(byte[] data)
    {
        using MemoryStream output = new();
        using (GZipStream gzip = new(output, CompressionLevel.Optimal, true))
        {
            gzip.Write(data, 0, data.Length);
        }

        return output.ToArray();
    }

    public static double GetCompressionRatio(int originalSize, int compressedSize)
    {
        if (originalSize == 0) return 0;

        return (1.0 - (double)compressedSize / originalSize) * 100.0;
    }
}