using System;
using System.Diagnostics;
using System.Text;

class RC4
{
    private readonly byte[] S = new byte[256];
    private int i;
    private int j;

    public RC4(byte[] key)
    {
        if (key == null || key.Length == 0) throw new ArgumentException("Ключ не должен быть пустым.");

        Initialize(key);
    }

    private void Initialize(byte[] key)
    {
        byte[] K = new byte[256];

        // Инициализация массива перестановок S и ключевого массива K
        for (int i = 0; i < 256; i++)
        {
            S[i] = (byte)i;
            K[i] = key[i % key.Length];
        }

        int j = 0;
        for (int i = 0; i < 256; i++)
        {
            j = (j + S[i] + K[i]) % 256;
            Swap(ref S[i], ref S[j]);
        }

        this.i = 0;
        this.j = 0;
    }

    private static void Swap(ref byte a, ref byte b)
    {
        (a, b) = (b, a);
    }

    public byte NextByte()
    {
        i = (i + 1) % 256;
        j = (j + S[i]) % 256;

        Swap(ref S[i], ref S[j]);

        int t = (S[i] + S[j]) % 256;
        return S[t];
    }

    public byte[] GenerateBytes(int count)
    {
        if (count < 0) throw new ArgumentException("Количество байтов не может быть отрицательным.");

        byte[] result = new byte[count];

        for (int k = 0; k < count; k++) result[k] = NextByte();

        return result;
    }

    public byte[] Encrypt(byte[] data, out TimeSpan elapsed)
    {
        if (data == null) throw new ArgumentNullException(nameof(data));

        byte[] result = new byte[data.Length];

        Stopwatch stopwatch = Stopwatch.StartNew();

        for (int k = 0; k < data.Length; k++)
        {
            byte gammaByte = NextByte();      // генерация очередного байта ПСП
            result[k] = (byte)(data[k] ^ gammaByte);
        }

        stopwatch.Stop();
        elapsed = stopwatch.Elapsed;

        return result;
    }

    public byte[] Decrypt(byte[] data, out TimeSpan elapsed)
    {
        return Encrypt(data, out elapsed);
    }
}

class Program
{
    static void Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;

        Console.WriteLine("Алгоритм RC4");
        Console.WriteLine("n = 8");
        Console.WriteLine("Ключ: 123, 125, 41, 84, 203");
        Console.WriteLine();

        byte[] key = { 123, 125, 41, 84, 203 };

        // Генерация первых N элементов ПСП
        Console.Write("Введите количество первых элементов ПСП для вывода: ");
        if (!int.TryParse(Console.ReadLine(), out int n) || n <= 0)
        {
            Console.WriteLine("Ошибка: нужно ввести положительное целое число.");
            return;
        }

        RC4 rc4 = new RC4(key);
        byte[] gamma = rc4.GenerateBytes(n);

        Console.WriteLine();
        Console.WriteLine($"Первые {n} элементов ПСП RC4:");
        int width = n.ToString().Length;

        for (int k = 0; k < n; k++)
        {
            string index = (k + 1).ToString().PadLeft(width, '0');
            Console.WriteLine($"{index}: {gamma[k]}");
        }

        // Шифрование текста
        Console.WriteLine();
        Console.Write("Введите текст для шифрования: ");
        string plainText = Console.ReadLine() ?? string.Empty;

        byte[] plainBytes = Encoding.UTF8.GetBytes(plainText);

        RC4 rc4Encrypt = new RC4(key);
        byte[] cipherBytes = rc4Encrypt.Encrypt(plainBytes, out TimeSpan encryptElapsed);

        string cipherBase64 = Convert.ToBase64String(cipherBytes);
        string cipherHex = BitConverter.ToString(cipherBytes).Replace("-", " ");
        string cipherString = Encoding.UTF8.GetString(cipherBytes);

        Console.WriteLine();
        Console.WriteLine("Результат шифрования:");
        Console.WriteLine($"Base64: {cipherBase64}");
        Console.WriteLine($"HEX:    {cipherHex}");
        Console.WriteLine($"String: {cipherString}");

        PrintSpeedStats("Оценка генерации ПСП во время шифрования", plainBytes.Length, encryptElapsed);

        RC4 rc4Decrypt = new RC4(key);
        byte[] decryptedBytes = rc4Decrypt.Decrypt(cipherBytes, out TimeSpan decryptElapsed);
        string decryptedText = Encoding.UTF8.GetString(decryptedBytes);

        Console.WriteLine();
        Console.WriteLine("Результат дешифрования:");
        Console.WriteLine(decryptedText);

        PrintSpeedStats("Оценка генерации ПСП во время дешифрования", cipherBytes.Length, decryptElapsed);

        // Отдельная оценка скорости генерации ПСП
        Console.WriteLine();
        Console.Write("Введите объем ПСП для отдельной оценки скорости (в байтах): ");
        if (!int.TryParse(Console.ReadLine(), out int testSize) || testSize <= 0)
        {
            Console.WriteLine("Ошибка: нужно ввести положительное целое число.");
            return;
        }

        RC4 rc4Test = new RC4(key);

        Stopwatch stopwatch = Stopwatch.StartNew();
        byte[] testStream = rc4Test.GenerateBytes(testSize);
        stopwatch.Stop();

        PrintSpeedStats("Результаты отдельной оценки скорости генерации ПСП", testSize, stopwatch.Elapsed);
    }

    static void PrintSpeedStats(string title, int byteCount, TimeSpan elapsed)
    {
        double milliseconds = elapsed.TotalMilliseconds;

        Console.WriteLine();
        Console.WriteLine(title + ":");
        Console.WriteLine($"Обработано байт: {byteCount}");
        Console.WriteLine($"Время: {milliseconds:F6} мс");
    }
}