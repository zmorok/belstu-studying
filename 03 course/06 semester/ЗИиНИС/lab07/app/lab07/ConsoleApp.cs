using System.Diagnostics;
using KnapsackLab7Console.Crypto;
using KnapsackLab7Console.MyEncoding;
using KnapsackLab7Console.Models;

namespace KnapsackLab7Console
{
    public sealed class ConsoleApp
    {
        public void Run()
        {
            while (true)
            {
                Console.Clear();
                Console.WriteLine("=== Рюкзачная криптосистема ===");
                Console.WriteLine("1. Выполнить шифрование/расшифрование");
                Console.WriteLine("2. Запустить эксперимент");
                Console.WriteLine("0. Выход");
                Console.Write("Выберите пункт: ");

                string? menu = Console.ReadLine();
                Console.WriteLine();

                switch (menu)
                {
                    case "1":
                        RunSingleMode();
                        break;
                    case "2":
                        RunExperimentMode();
                        break;
                    case "0":
                        return;
                    default:
                        Console.WriteLine("Некорректный пункт меню.\n");
                        break;
                }

                Console.WriteLine("Нажмите любую клавишу, чтобы продолжить...");
                Console.ReadKey();
            }
        }

        private void RunSingleMode()
        {
            string input = ReadNonEmpty("Введите ФИО / текст: ");
            EncodingMode mode = ReadMode();
            int minZ = mode == EncodingMode.Base64 ? 6 : 8;
            int z = ReadInt($"Введите z (минимум {minZ}): ", minZ, 256);

            Console.WriteLine("\nГенерация ключей...");
            var keys = KnapsackCrypto.GenerateKeys(z, mode);

            Console.WriteLine("\n--- Тайный ключ (сверхвозрастающая последовательность) ---");
            for (int i = 0; i < keys.SecretKey.Count; i++)
            {
                Console.WriteLine($"d[{i}] = {keys.SecretKey[i]}");
            }

            Console.WriteLine($"\nСтарший элемент имеет битность: {BigIntegerUtils.GetBitLength(keys.SecretKey[^1])}");

            Console.WriteLine("\n--- Открытый ключ (нормальная последовательность) ---");
            for (int i = 0; i < keys.PublicKey.Count; i++)
            {
                Console.WriteLine($"e[{i}] = {keys.PublicKey[i]}");
            }

            Console.WriteLine($"\nn = {keys.N}");
            Console.WriteLine($"a = {keys.A}");
            Console.WriteLine($"a^-1 mod n = {keys.AInverse}");

            var result = KnapsackCrypto.EncryptDecrypt(input, keys);

            Console.WriteLine("\n--- Результаты ---");
            Console.WriteLine($"Подготовленный текст: {result.PreparedPlainText}");
            Console.WriteLine($"Расшифрованный текст: {result.DecryptedText}");

            Console.WriteLine("\nШифртекст:");
            Console.WriteLine(string.Join(" ", result.CipherBlocks));

            double encMs = result.EncryptTicks * 1000.0 / Stopwatch.Frequency;
            double decMs = result.DecryptTicks * 1000.0 / Stopwatch.Frequency;

            Console.WriteLine($"\nВремя шифрования: {encMs:F6} мс");
            Console.WriteLine($"Время расшифрования: {decMs:F6} мс");

            Console.WriteLine();
        }

        private void RunExperimentMode()
        {
            string input = ReadNonEmpty("Введите ФИО / текст для эксперимента: ");
            EncodingMode mode = ReadMode();

            int[] zValues = mode == EncodingMode.Base64
                ? new[] { 6, 8, 10, 12, 16, 24, 32, 48, 64 }
                : new[] { 8, 10, 12, 16, 24, 32, 48, 64 };

            string report = KnapsackCrypto.RunExperiment(input, mode, zValues);
            Console.WriteLine(report);
            Console.WriteLine();
        }

        private static string ReadNonEmpty(string prompt)
        {
            while (true)
            {
                Console.Write(prompt);
                string? value = Console.ReadLine();

                if (!string.IsNullOrWhiteSpace(value))
                    return value.Trim();

                Console.WriteLine("Пустой ввод недопустим.");
            }
        }

        private static int ReadInt(string prompt, int min, int max)
        {
            while (true)
            {
                Console.Write(prompt);
                string? raw = Console.ReadLine();

                if (int.TryParse(raw, out int value) && value >= min && value <= max)
                    return value;

                Console.WriteLine($"Введите целое число от {min} до {max}.");
            }
        }

        private static EncodingMode ReadMode()
        {
            while (true)
            {
                Console.WriteLine("Выберите кодировку:");
                Console.WriteLine("1. Base64");
                Console.WriteLine("2. ASCII");
                Console.Write("Ваш выбор: ");
                string? raw = Console.ReadLine();

                if (raw == "1") return EncodingMode.Base64;
                if (raw == "2") return EncodingMode.ASCII;

                Console.WriteLine("Некорректный выбор.\n");
            }
        }
    }
}