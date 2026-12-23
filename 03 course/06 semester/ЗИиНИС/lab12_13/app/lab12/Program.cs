using System.Drawing;
using System.Drawing.Imaging;
using System.Text;

namespace Lab12LsbConsole;

internal static class Program
{
    private static readonly byte[] LSBStart = Encoding.ASCII.GetBytes("LSB1");

    private static int Main()
    {
        Console.OutputEncoding = Encoding.UTF8;

        try
        {
            RunInteractiveMenu();
            return 0;
        }
        catch (Exception ex)
        {
            Console.WriteLine("Ошибка: " + ex.Message);
            return 1;
        }
    }

    private static void RunInteractiveMenu()
    {
        while (true)
        {
            Console.Clear();
            Console.WriteLine("Реализация метода LSB");
            Console.WriteLine(new string('=', 45));
            Console.WriteLine("1. Встроить сообщение в PNG-контейнер");
            Console.WriteLine("2. Извлечь сообщение из стеганоконтейнера");
            Console.WriteLine("3. Сформировать цветовую матрицу битового уровня");
            Console.WriteLine("4. Сформировать карту изменений");
            Console.WriteLine("0. Выход");
            Console.WriteLine();

            _ = int.TryParse(ReadRequiredInput("Выберите пункт: "), out int choice);
            Console.WriteLine();

            try
            {
                switch (choice)
                {
                    case 1: RunEmbedDialog(); Pause(); break;
                    case 2: RunExtractDialog(); Pause(); break;
                    case 3: RunMatrixDialog(); Pause(); break;
                    case 4: RunDiffDialog(); Pause(); break;
                    case 0: return;
                    default: Console.WriteLine("Такого пункта нет. Введите цифру от 0 до 4."); Pause(); break;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("\nОшибка: " + ex.Message);
                Pause();
            }
        }
    }

    private static void RunEmbedDialog()
    {
        Console.WriteLine("Встраивание сообщения");
        Console.WriteLine(new string('-', 45));

        string coverPath = AddExtensionIfMissing(ReadRequiredInput("Путь к исходному PNG-контейнеру: "), ".png");
        string messagePath = AddExtensionIfMissing(ReadRequiredInput("Путь к файлу сообщения: "), ".txt");
        string outputPath = AddExtensionIfMissing(ReadRequiredInput("Куда сохранить стеганоконтейнер: "), ".png");
        (LsbMethod method, string key) = ReadMethodAndKey();
        int bitLevel = ReadIntInput("Уровень бита для записи от 1 до 8 [1]: ", 1, 8, 1);

        Console.WriteLine();
        Embed(coverPath, messagePath, outputPath, method, key, bitLevel);
    }

    private static void RunExtractDialog()
    {
        Console.WriteLine("Извлечение сообщения");
        Console.WriteLine(new string('-', 45));

        string stegoPath = AddExtensionIfMissing(ReadRequiredInput("Путь к стеганоконтейнеру: "), ".png");
        string outputPath = AddExtensionIfMissing(ReadRequiredInput("Куда сохранить извлеченное сообщение: "), ".txt");
        (LsbMethod method, string key) = ReadMethodAndKey();
        int bitLevel = ReadIntInput("Уровень бита для извлечения от 1 до 8 [1]: ", 1, 8, 1);

        Console.WriteLine();
        Extract(stegoPath, outputPath, method, key, bitLevel);
    }

    private static void RunMatrixDialog()
    {
        Console.WriteLine("Цветовая матрица битового уровня");
        Console.WriteLine(new string('-', 45));

        string imagePath = AddExtensionIfMissing(ReadRequiredInput("Путь к изображению: "), ".png");
        string outputPath = AddExtensionIfMissing(ReadRequiredInput("Куда сохранить матрицу: "), ".png");
        int level = ReadIntInput("Уровень бита для матрицы от 1 до 8 [1]: ", 1, 8, 1);

        Console.WriteLine();
        Matrix(imagePath, outputPath, level);
    }

    private static void RunDiffDialog()
    {
        Console.WriteLine("Карта изменений контейнера");
        Console.WriteLine(new string('-', 45));

        string coverPath = AddExtensionIfMissing(ReadRequiredInput("Путь к исходному контейнеру: "), ".png");
        string stegoPath = AddExtensionIfMissing(ReadRequiredInput("Путь к стеганоконтейнеру: "), ".png");
        string outputPath = AddExtensionIfMissing(ReadRequiredInput("Куда сохранить карту изменений: "), ".png");

        Console.WriteLine();
        Diff(coverPath, stegoPath, outputPath);
    }

    private static (LsbMethod Method, string Key) ReadMethodAndKey()
    {
        Console.WriteLine();
        Console.WriteLine("Метод размещения битового потока:");
        Console.WriteLine("1. Последовательный — R, G, B по порядку");
        Console.WriteLine("2. Псевдослучайный — по ключу");

        while (true)
        {
            _ = int.TryParse(ReadRequiredInput("Выберите метод [1/2]: "), out int choice);
            switch (choice)
            {
                case 1:
                    return (LsbMethod.Sequential, "lab12-key");

                case 2:
                    string key = ReadOptionalInput("Ключ для псевдослучайного размещения [lab12-key]: ", "lab12-key");
                    return (LsbMethod.Random, key);

                default:
                    Console.WriteLine("Введите 1 или 2.");
                    break;
            }
        }
    }

    private static string ReadRequiredInput(string prompt)
    {
        while (true)
        {
            Console.Write(prompt);
            string? value = Console.ReadLine();
            value = CleanConsoleValue(value);
            if (!string.IsNullOrWhiteSpace(value)) return value;
            Console.WriteLine("Значение не должно быть пустым.");
        }
    }

    private static string ReadOptionalInput(string prompt, string defaultValue)
    {
        Console.Write(prompt);
        string? value = Console.ReadLine();
        value = CleanConsoleValue(value);
        return string.IsNullOrWhiteSpace(value) ? defaultValue : value;
    }

    private static int ReadIntInput(string prompt, int min, int max, int defaultValue)
    {
        while (true)
        {
            Console.Write(prompt);
            string? value = Console.ReadLine();
            value = CleanConsoleValue(value);
            if (string.IsNullOrWhiteSpace(value)) return defaultValue;
            if (int.TryParse(value, out int result) && result >= min && result <= max) return result;
            Console.WriteLine($"Введите целое число от {min} до {max}.");
        }
    }

    private static string CleanConsoleValue(string? value)
    {
        if (value is null) return string.Empty;
        value = value.Trim();
        if (
            value.Length >= 2 &&
            (
                (value[0] == '"' && value[^1] == '"') ||
                (value[0] == '\'' && value[^1] == '\'')
            )
        ) value = value[1..^1];

        return value.Trim();
    }

    private static string AddExtensionIfMissing(string path, string extension)
    {
        path = CleanConsoleValue(path);
        return path.EndsWith(extension, StringComparison.OrdinalIgnoreCase) ? path : path + extension;
    }

    private static void Pause()
    {
        Console.WriteLine();
        Console.Write("Нажмите Enter, чтобы вернуться в меню...");
        Console.ReadLine();
    }

    private static void Embed(string coverPath, string messagePath, string outputPath, LsbMethod method, string key, int bitLevel)
    {
        ValidateBitLevel(bitLevel);

        byte[] messageBytes = File.ReadAllBytes(messagePath);
        byte[] payload = BuildPayload(messageBytes);
        List<int> bits = BytesToBits(payload);

        using Bitmap source = LoadBitmapAsArgb(coverPath);
        int capacityBits = source.Width * source.Height * 3;

        if (bits.Count > capacityBits)
        {
            int maxBytes = (capacityBits / 8) - 8;
            throw new InvalidOperationException(
                $"Контейнер слишком маленький. Нужно {bits.Count} бит, доступно {capacityBits} бит. " +
                $"Максимальный размер сообщения примерно {maxBytes} байт."
            );
        }

        int[] positions = BuildPositions(capacityBits, bits.Count, method, key);
        using Bitmap result = new(source.Width, source.Height, PixelFormat.Format32bppArgb);

        for (int y = 0; y < source.Height; y++)
            for (int x = 0; x < source.Width; x++)
                result.SetPixel(x, y, source.GetPixel(x, y));

        for (int i = 0; i < bits.Count; i++)
            WriteBitToSlot(result, positions[i], bits[i], bitLevel);

        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outputPath)) ?? ".");
        result.Save(outputPath, ImageFormat.Png);

        Console.WriteLine("Готово: сообщение встроено.");
        Console.WriteLine($"Метод: {method}");
        Console.WriteLine($"Уровень бита записи: {bitLevel}");
        Console.WriteLine($"Размер сообщения: {messageBytes.Length} байт");
        Console.WriteLine($"Использовано: {bits.Count} бит из {capacityBits} бит ({bits.Count * 100.0 / capacityBits:F4}%)");
        Console.WriteLine($"Файл: {outputPath}");
    }

    private static void Extract(string stegoPath, string outputPath, LsbMethod method, string key, int bitLevel)
    {
        ValidateBitLevel(bitLevel);

        using Bitmap image = LoadBitmapAsArgb(stegoPath);
        int capacityBits = image.Width * image.Height * 3;

        int headerBitsCount = 8 * 8; // 4 байта LSB1 + 4 байта длины сообщения
        int[] headerPositions = BuildPositions(capacityBits, headerBitsCount, method, key);
        byte[] headerBytes = BitsToBytes(headerPositions.Select(pos => ReadBitFromSlot(image, pos, bitLevel)).ToList());

        if (!headerBytes.Take(4).SequenceEqual(LSBStart))
        {
            throw new InvalidOperationException(
                "В контейнере не найден заголовок LSB1. Проверь метод, ключ, уровень бита или сам файл."
            );
        }

        int messageLength = BitConverter.ToInt32(headerBytes, 4);
        if (messageLength < 0)
            throw new InvalidOperationException("Некорректная длина сообщения в контейнере.");

        int totalBitsCount = (8 + messageLength) * 8;
        if (totalBitsCount > capacityBits)
            throw new InvalidOperationException("Длина сообщения больше вместимости контейнера. Файл поврежден или выбран неверный ключ/уровень бита.");

        int[] allPositions = BuildPositions(capacityBits, totalBitsCount, method, key);
        byte[] allBytes = BitsToBytes(allPositions.Select(pos => ReadBitFromSlot(image, pos, bitLevel)).ToList());
        byte[] messageBytes = allBytes.Skip(8).Take(messageLength).ToArray();

        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outputPath)) ?? ".");
        File.WriteAllBytes(outputPath, messageBytes);

        Console.WriteLine("Готово: сообщение извлечено.");
        Console.WriteLine($"Метод: {method}");
        Console.WriteLine($"Уровень бита извлечения: {bitLevel}");
        Console.WriteLine($"Размер сообщения: {messageBytes.Length} байт");
        Console.WriteLine($"Файл: {outputPath}");
    }

    private static void Matrix(string imagePath, string outputPath, int level)
    {
        ValidateBitLevel(level);

        using Bitmap image = LoadBitmapAsArgb(imagePath);
        using Bitmap matrix = new(image.Width, image.Height, PixelFormat.Format32bppArgb);
        int shift = level - 1;

        for (int y = 0; y < image.Height; y++)
        {
            for (int x = 0; x < image.Width; x++)
            {
                Color c = image.GetPixel(x, y);
                int r = ((c.R >> shift) & 1) == 1 ? 255 : 0;
                int g = ((c.G >> shift) & 1) == 1 ? 255 : 0;
                int b = ((c.B >> shift) & 1) == 1 ? 255 : 0;
                matrix.SetPixel(x, y, Color.FromArgb(255, r, g, b));
            }
        }

        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outputPath)) ?? ".");
        matrix.Save(outputPath, ImageFormat.Png);
        Console.WriteLine($"Готово: цветовая матрица {level}-го битового уровня сохранена: {outputPath}");
    }

    private static void Diff(string coverPath, string stegoPath, string outputPath)
    {
        using Bitmap cover = LoadBitmapAsArgb(coverPath);
        using Bitmap stego = LoadBitmapAsArgb(stegoPath);

        if (cover.Width != stego.Width || cover.Height != stego.Height)
            throw new InvalidOperationException("Размеры исходного контейнера и стеганоконтейнера не совпадают.");

        using Bitmap diff = new(cover.Width, cover.Height, PixelFormat.Format32bppArgb);
        int changed = 0;

        for (int y = 0; y < cover.Height; y++)
        {
            for (int x = 0; x < cover.Width; x++)
            {
                Color a = cover.GetPixel(x, y);
                Color b = stego.GetPixel(x, y);

                bool isChanged = a.R != b.R || a.G != b.G || a.B != b.B;
                if (isChanged)
                {
                    changed++;
                    diff.SetPixel(x, y, Color.FromArgb(255, 255, 0, 0));
                }
                else
                {
                    int gray = (a.R + a.G + a.B) / 3;
                    diff.SetPixel(x, y, Color.FromArgb(255, gray, gray, gray));
                }
            }
        }

        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outputPath)) ?? ".");
        diff.Save(outputPath, ImageFormat.Png);
        Console.WriteLine($"Готово: карта изменений сохранена: {outputPath}");
        Console.WriteLine($"Измененных пикселей: {changed} из {cover.Width * cover.Height} ({changed * 100.0 / (cover.Width * cover.Height):F4}%)");
    }

    private static byte[] BuildPayload(byte[] messageBytes)
    {
        byte[] lengthBytes = BitConverter.GetBytes(messageBytes.Length);
        return LSBStart.Concat(lengthBytes).Concat(messageBytes).ToArray();
    }

    private static List<int> BytesToBits(byte[] bytes)
    {
        List<int> bits = new(bytes.Length * 8);
        foreach (byte value in bytes)
        {
            for (int bit = 7; bit >= 0; bit--)
                bits.Add((value >> bit) & 1);
        }
        return bits;
    }

    private static byte[] BitsToBytes(List<int> bits)
    {
        if (bits.Count % 8 != 0)
            throw new ArgumentException("Количество бит должно быть кратно 8.");

        byte[] bytes = new byte[bits.Count / 8];
        for (int i = 0; i < bytes.Length; i++)
        {
            int value = 0;
            for (int bit = 0; bit < 8; bit++)
                value = (value << 1) | bits[i * 8 + bit];

            bytes[i] = (byte)value;
        }
        return bytes;
    }

    private static int[] BuildPositions(int capacityBits, int neededBits, LsbMethod method, string key)
    {
        if (method == LsbMethod.Sequential)
            return Enumerable.Range(0, neededBits).ToArray();

        int[] positions = Enumerable.Range(0, capacityBits).ToArray();
        XorShift32 rng = new(HashKey(key));

        for (int i = positions.Length - 1; i > 0; i--)
        {
            int j = (int)(rng.NextUInt() % (uint)(i + 1));
            (positions[i], positions[j]) = (positions[j], positions[i]);
        }

        return positions.Take(neededBits).ToArray();
    }

    private static void WriteBitToSlot(Bitmap image, int slot, int bit, int level)
    {
        ValidateBitLevel(level);

        int pixelIndex = slot / 3;
        int channel = slot % 3;
        int x = pixelIndex % image.Width;
        int y = pixelIndex / image.Width;

        int shift = level - 1;
        int mask = 1 << shift;

        Color c = image.GetPixel(x, y);
        int r = c.R, g = c.G, b = c.B;

        switch (channel)
        {
            case 0: r = (r & ~mask) | (bit << shift); break;
            case 1: g = (g & ~mask) | (bit << shift); break;
            case 2: b = (b & ~mask) | (bit << shift); break;
        }

        image.SetPixel(x, y, Color.FromArgb(c.A, r, g, b));
    }

    private static int ReadBitFromSlot(Bitmap image, int slot, int level)
    {
        ValidateBitLevel(level);

        int pixelIndex = slot / 3;
        int channel = slot % 3;
        int x = pixelIndex % image.Width;
        int y = pixelIndex / image.Width;
        int shift = level - 1;

        Color c = image.GetPixel(x, y);
        return channel switch
        {
            0 => (c.R >> shift) & 1,
            1 => (c.G >> shift) & 1,
            2 => (c.B >> shift) & 1,
            _ => throw new InvalidOperationException()
        };
    }

    private static void ValidateBitLevel(int level)
    {
        if (level is < 1 or > 8)
            throw new ArgumentOutOfRangeException(nameof(level), "Уровень бита должен быть от 1 до 8.");
    }

    private static Bitmap LoadBitmapAsArgb(string path)
    {
        if (!File.Exists(path))
            throw new FileNotFoundException("Файл не найден", path);

        using Bitmap original = new(path);
        Bitmap copy = new(original.Width, original.Height, PixelFormat.Format32bppArgb);
        using Graphics g = Graphics.FromImage(copy);
        g.DrawImage(original, 0, 0, original.Width, original.Height);
        return copy;
    }

    private static uint HashKey(string key)
    {
        unchecked
        {
            uint hash = 2166136261;
            foreach (byte b in Encoding.UTF8.GetBytes(key))
            {
                hash ^= b;
                hash *= 16777619;
            }
            return hash == 0 ? 1u : hash;
        }
    }
}

internal enum LsbMethod
{
    Sequential,
    Random
}

internal sealed class XorShift32
{
    private uint _state;

    public XorShift32(uint seed)
    {
        _state = seed == 0 ? 1u : seed;
    }

    public uint NextUInt()
    {
        uint x = _state;
        x ^= x << 13;
        x ^= x >> 17;
        x ^= x << 5;
        _state = x;
        return x;
    }
}
