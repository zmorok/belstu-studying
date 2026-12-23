using System;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text;

internal static class Program
{
    private static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        while (true)
        {
            Console.WriteLine("1 — Вычислить SHA-256 для сообщения");
            Console.WriteLine("2 — Оценить быстродействие SHA-256");
            Console.WriteLine("3 — Выполнить всё");
            Console.WriteLine("0 — Выход");
            Console.Write("Выберите пункт: ");

            string? choice = Console.ReadLine();
            Console.WriteLine();

            switch (choice)
            {
                case "1":
                    HashUserMessage();
                    break;

                case "2":
                    BenchmarkSha256();
                    break;

                case "3":
                    HashUserMessage();
                    BenchmarkSha256();
                    break;

                case "0":
                    return;

                default:
                    Console.WriteLine("Ошибка: выбран неверный пункт меню.");
                    break;
            }

            Console.WriteLine();
        }
    }

    private static void HashUserMessage()
    {
        Console.Write("Введите сообщение для хеширования: ");
        string message = Console.ReadLine() ?? string.Empty;

        byte[] inputBytes = Encoding.UTF8.GetBytes(message);
        byte[] hashBytes = ComputeSha256(inputBytes);

        string hexHash = ConvertToHex(hashBytes);
        string base64Hash = Convert.ToBase64String(hashBytes);

        Console.WriteLine();
        Console.WriteLine("Исходное сообщение:");
        Console.WriteLine(message);

        Console.WriteLine();
        Console.WriteLine($"Длина сообщения в символах: {message.Length}");
        Console.WriteLine($"Длина сообщения в байтах: {inputBytes.Length}");

        Console.WriteLine();
        Console.WriteLine("SHA-256 в HEX:");
        Console.WriteLine(hexHash);

        Console.WriteLine();
        Console.WriteLine("SHA-256 в Base64:");
        Console.WriteLine(base64Hash);
    }

    private static byte[] ComputeSha256(byte[] inputBytes)
    {
        return SHA256.HashData(inputBytes);
    }

    private static string ConvertToHex(byte[] bytes)
    {
        StringBuilder builder = new(bytes.Length * 2);

        foreach (byte b in bytes)
        {
            builder.Append(b.ToString("x2"));
        }

        return builder.ToString();
    }

    private static void BenchmarkSha256()
    {
        Console.WriteLine("Оценка быстродействия SHA-256");
        Console.WriteLine();

        int[] dataSizes =
        {
            64,
            256,
            1024,
            4096,
            16384,
            65536,
            262144,
            1048576,
            5242880,
            10485760
        };

        const int iterations = 1000;

        Console.WriteLine($"Количество повторов для каждого размера: {iterations}");
        Console.WriteLine();

        Console.WriteLine(
            "{0,15} | {1,18} | {2,18} | {3,15}",
            "Размер данных",
            "Общее время, мс",
            "Среднее время, мс",
            "Скорость, МБ/с"
        );

        Console.WriteLine(new string('-', 78));

        foreach (int size in dataSizes)
        {
            byte[] data = GenerateTestData(size);

            ComputeSha256(data);

            Stopwatch stopwatch = Stopwatch.StartNew();

            for (int i = 0; i < iterations; i++)
            {
                ComputeSha256(data);
            }

            stopwatch.Stop();

            double totalMilliseconds = stopwatch.Elapsed.TotalMilliseconds;
            double averageMilliseconds = totalMilliseconds / iterations;

            double totalMegabytes = (size * iterations) / 1024.0 / 1024.0;
            double speed = totalMegabytes / stopwatch.Elapsed.TotalSeconds;

            Console.WriteLine(
                "{0,15} | {1,18:F3} | {2,18:F6} | {3,15:F2}",
                FormatBytes(size),
                totalMilliseconds,
                averageMilliseconds,
                speed
            );
        }
    }

    private static byte[] GenerateTestData(int size)
    {
        byte[] data = new byte[size];

        for (int i = 0; i < data.Length; i++)
        {
            data[i] = (byte)(i % 256);
        }

        return data;
    }

    private static string FormatBytes(int bytes)
    {
        if (bytes >= 1024 * 1024)
        {
            return $"{bytes / 1024 / 1024} МБ";
        }

        if (bytes >= 1024)
        {
            return $"{bytes / 1024} КБ";
        }

        return $"{bytes} Б";
    }
}