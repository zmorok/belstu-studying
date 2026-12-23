using System.Text;
using lab04;

internal static class TextTools
{
    public static Dictionary<char, int> Frequency(string text)
    {
        return text
            .GroupBy(c => c)
            .OrderBy(g => g.Key)
            .ToDictionary(g => g.Key, g => g.Count());
    }

    public static void PrintAnalysis(string title, string text)
    {
        var freq = Frequency(text);

        Console.WriteLine(title);
        Console.WriteLine($"Текст: {text}");
        Console.WriteLine($"Длина: {text.Length}");
        Console.WriteLine($"Различных символов: {freq.Count}"); 
        Console.WriteLine("Частоты:");

        foreach (var pair in freq)
        {
            Console.WriteLine($"  {pair.Key} : {pair.Value,2}");
        }

        Console.WriteLine(new string('-', 60));
    }
}

internal static class Program
{
    private static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;

        string raw = "FIO Zhuk Dmitry Sergeevich";
        string plain = raw.Replace(' ', 'X').ToUpperInvariant();

        const int leftStep = 3;
        const int middleStep = 1;
        const int rightStep = 3;

        string[] initialSettings =
        {
            "ZCX",
            "WZA",
            "UHL",
            "SXT",
            "ABT",
            "OPN",
            "KLM",
            "HUA"
        };

        Console.WriteLine("Исходный текст (raw): " + raw);

        TextTools.PrintAnalysis("Нормализованный текст (plain): ", plain);

        foreach (string setting in initialSettings)
        {
            var machineEncrypt = new Enigma(setting, leftStep, middleStep, rightStep);
            string cipher = machineEncrypt.Encrypt(plain);

            var machineDecrypt = new Enigma(setting, leftStep, middleStep, rightStep);
            string decryp = machineDecrypt.Decrypt(cipher);

            Console.WriteLine($"Начальная установка роторов: {setting}");
            Console.WriteLine($"Шифртекст: {cipher}");
            Console.WriteLine($"Расшифровка: {decryp}");
            Console.WriteLine($"Совпадает? - {(string.Compare(plain, decryp) == 0 ? "ДА" : "НЕТ")}");
            TextTools.PrintAnalysis($"Анализ шифртекста для установки {setting}", cipher);
        }
    }
}