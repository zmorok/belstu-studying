using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;
using lab03;

internal class Program
{
    private static int read()
    {
        while (true)
        {
            string? s = Console.ReadLine();
            if (int.TryParse(s, out int value)) return value;
            Console.Write("Ошибка ввода. Введите целое число: ");
        }
    }

    private static void PrintLetterFrequency(string text, string label)
    {
        Dictionary<char, int> frequency = new Dictionary<char, int>();

        foreach (char c in text)
        {
            if (frequency.ContainsKey(c)) frequency[c]++;
            else frequency[c] = 1;
        }

        Console.WriteLine($"\n{label}:");
        foreach (var pair in frequency.OrderBy(x => x.Key))
        {
            Console.WriteLine($"{pair.Key}\t{pair.Value}");
        }
    }

    private static void Main()
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.InputEncoding = Encoding.UTF8;

        Console.WriteLine("1 - пример фразы;\n2 - пример файла;\n");

        int choice = read();
        Console.WriteLine();

        switch (choice)
        {
            case 1:
                {
                    Console.WriteLine($"1 - Маршрутная перестановка;\n2 - Множественная перестановки (Key1 - {"Żuk".ToLower()}; Key2 - {"Dmitrij".ToLower()});\n");
                    int choice1 = read();
                    Console.WriteLine();

                    var sw = new Stopwatch();
                    string word = "jak się masz, przyjacielu";
                    Console.WriteLine($"фраза:\n\"{word}\"\n");

                    List<string> symbols = [",", ".", "-", "\n", "\r", "!", "?", ":", ";",
                                            "\"","'", "„", "”", "—", "’"];

                    foreach (var sym in symbols) word = word.Replace(sym, "");
                    word = Regex.Replace(word, @"\d+", "");

                    Console.WriteLine($"нормализованная фраза:\n\"{word}\"\n");
                    PrintLetterFrequency(word, "Частота букв в открытом тексте");

                    string encrypted, decrypted;
                    switch (choice1)
                    {
                        case 1:
                            {
                                sw.Start();
                                encrypted = Route.Encrypt(word);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                encrypted = Multiple.Encrypt(word);
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    encrypted = encrypted.TrimEnd(' ');
                    Console.WriteLine($"зашифрованная фраза:\n\"{encrypted}\"\n");
                    Console.WriteLine($"время шифрования: {sw.Elapsed} сек.");
                    PrintLetterFrequency(encrypted, "Частота букв в зашифрованном тексте");

                    sw.Reset();
                    switch (choice1)
                    {
                        case 1:
                            {
                                sw.Start();
                                decrypted = Route.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                decrypted = Multiple.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"расшифрованная фраза:\n\"{decrypted}\"\n");
                    Console.WriteLine($"время расшифрования: {sw.Elapsed} сек.");

                    Console.WriteLine("фразы совпадают? - " + (string.Compare(decrypted, word) == 0 ? "ДА" : "НЕТ"));
                }
                break;
            case 2:
                {
                    Console.WriteLine("1 - Маршрутная перестановка;\n2 - Множественная перестановки (Key1 - имя; Key2 - фамилия);\n");
                    int choice2 = read();
                    Console.WriteLine();

                    var sw = new Stopwatch();
                    string text = File.ReadAllText("file.txt", Encoding.UTF8).ToLower();

                    Console.WriteLine($"текст файла:\n{text}\n");

                    List<string> symbols = [",", ".", "-", "\n", "\r", "!", "?", ":", ";",
                                            "\"","'", "„", "”", "—", "’"];

                    foreach (var sym in symbols) text = text.Replace(sym, "");
                    text = Regex.Replace(text, @"\d+", "");

                    Console.WriteLine($"нормализованный текст:\n\"{text}\"\n");
                    PrintLetterFrequency(text, "Частота букв в открытом тексте");

                    string encrypted, decrypted;
                    switch (choice2)
                    {
                        case 1:
                            {
                                sw.Start();
                                encrypted = Route.Encrypt(text);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                encrypted = Multiple.Encrypt(text);
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"зашифрованная фраза:\n\"{encrypted}\"\n");
                    Console.WriteLine($"время шифрования: {sw.Elapsed} сек.");
                    PrintLetterFrequency(encrypted, "Частота букв в зашифрованном тексте");

                    sw.Reset();
                    switch (choice2)
                    {
                        case 1:
                            {
                                sw.Start();
                                decrypted = Route.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                decrypted = Multiple.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"расшифрованная фраза:\n\"{decrypted}\"\n");
                    Console.WriteLine($"время расшифрования: {sw.Elapsed} сек.");

                    Console.WriteLine("фразы совпадают? - " + (string.Compare(decrypted, text) == 0 ? "ДА" : "НЕТ"));
                }
                break;
            default:
                Console.WriteLine("Неверный выбор, завершение программы...");
                break;
        }
    }
}

public static class PolishAlphabetClass
{
    public static readonly string PolishUp = "AĄBCĆDEĘFGHIJKLŁMNŃOÓPQRSŚTUVWXYZŹŻ ";
    public static readonly char[] PolishAlphabetUpper = "AĄBCĆDEĘFGHIJKLŁMNŃOÓPRSŚTUWYZŹŻ ".ToCharArray();
    public static readonly char[] PolishAlphabetLower = "aąbcćdeęfghijklłmnńoóprsśtuwyzźż ".ToCharArray();
    public static readonly int PolishLength = PolishUp.Length - 1;
}
