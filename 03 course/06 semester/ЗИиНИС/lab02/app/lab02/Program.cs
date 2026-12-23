using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;
using static System.Net.Mime.MediaTypeNames;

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
                    Console.WriteLine("1 - Афинный шифр Цезаря;\n2 - Шифр Порты;\n");
                    int choice1 = read();
                    Console.WriteLine();

                    var sw = new Stopwatch();
                    string word = "jak się masz, przyjacielu";
                    Console.WriteLine($"фраза:\n{word}\n");

                    List<string> symbols = [",", ".", "-", "\n", "\r", "!", "?", ":", ";",
                                            "\"","'", "„", "”", "—", "’"];

                    foreach (var sym in symbols) word = word.Replace(sym, "");
                    word = Regex.Replace(word, @"\d+", "");

                    Console.WriteLine($"нормализованная фраза:\n{word}\n");
                    PrintLetterFrequency(word, "Частота букв в открытом тексте");

                    string encrypted, decrypted;
                    switch (choice1)
                    {
                        case 1:
                            {
                                sw.Start();
                                encrypted = Afin.Encrypt(word);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                encrypted = Porta.Encrypt(word);
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"зашифрованная фраза:\n{encrypted}\n");
                    Console.WriteLine($"время шифрования: {sw.Elapsed} сек.");
                    PrintLetterFrequency(encrypted, "Частота букв в зашифрованном тексте");

                    sw.Reset();
                    switch (choice1)
                    {
                        case 1:
                            {
                                sw.Start();
                                decrypted = Afin.Decrypt(encrypted);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                decrypted = Porta.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"расшифрованная фраза:\n{decrypted}\n");
                    Console.WriteLine($"время расшифрования: {sw.Elapsed} сек.");

                    Console.WriteLine("фразы совпадают? - " + (string.Compare(decrypted, word) == 0 ? "ДА" : "НЕТ"));
                    Console.ReadKey();
                }
                break;
            case 2:
                {
                    Console.WriteLine("1 - Афинный шифр Цезаря;\n2 - Шифр Порты;\n");
                    int choice2 = read();
                    Console.WriteLine();

                    var sw = new Stopwatch();
                    string text = File.ReadAllText("file.txt", Encoding.UTF8).ToLower();

                    Console.WriteLine($"текст файла:\n{text}\n");

                    List<string> symbols = [",", ".", "-", "\n", "\r", "!", "?", ":", ";",
                                            "\"","'", "„", "”", "—", "’"];

                    foreach (var sym in symbols) text = text.Replace(sym, "");
                    text = Regex.Replace(text, @"\d+", "");

                    Console.WriteLine($"нормализованный текст:\n{text}\n");
                    PrintLetterFrequency(text, "Частота букв в открытом тексте");

                    string encrypted, decrypted;
                    switch (choice2)
                    {
                        case 1:
                            {
                                sw.Start();
                                encrypted = Afin.Encrypt(text);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                encrypted = Porta.Encrypt(text);
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"зашифрованная фраза:\n{encrypted}\n");
                    Console.WriteLine($"время шифрования: {sw.Elapsed} сек.");
                    PrintLetterFrequency(encrypted, "Частота букв в зашифрованном тексте");

                    sw.Reset();
                    switch (choice2)
                    {
                        case 1:
                            {
                                sw.Start();
                                decrypted = Afin.Decrypt(encrypted);
                                sw.Stop();
                            }
                            break;
                        case 2:
                            {
                                sw.Start();
                                decrypted = Porta.Decrypt(encrypted).TrimEnd(' ');
                                sw.Stop();
                            }
                            break;
                        default:
                            return;
                    }

                    Console.WriteLine($"расшифрованная фраза:\n{decrypted}\n");
                    Console.WriteLine($"время расшифрования: {sw.Elapsed} сек.");

                    Console.WriteLine("фразы совпадают? - " + (string.Compare(decrypted, text) == 0 ? "ДА" : "НЕТ"));
                    Console.ReadKey();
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
    public static readonly int PolishLength = PolishUp.Length;
}

public static class Afin
{
    public static readonly char[] PolishAlphabet = PolishAlphabetClass.PolishUp.ToLower().ToCharArray();
    public static int a = 5;
    public static int b = 7;

    public static string Encrypt(string s)
    {
        if (NOD(a, PolishAlphabetClass.PolishLength) != 1)
        {
            Console.WriteLine($"Число 'a' = {a} и 'мощность алфавита' = {PolishAlphabetClass.PolishLength} не взаимно просты!");
            Console.WriteLine($"NOD({a},{PolishAlphabetClass.PolishLength}) = {NOD(a, PolishAlphabetClass.PolishLength)}");
            return "";
        }

        string result = "";

        foreach (var c in s)
        {
            int x = Array.IndexOf(PolishAlphabet, c);
            if (x == -1) result += c;
            else
            {
                int encryptedIndex = (a * x + b) % PolishAlphabetClass.PolishLength;
                result += PolishAlphabet[encryptedIndex];
            }
        }

        return result;
    }

    public static string Decrypt(string s)
    {
        string result = "";

        int aInverse = ModInverse(a, PolishAlphabetClass.PolishLength);
        if (aInverse == -1)
        {
            Console.WriteLine("Расшифровка невозможна (-1)");
            return "";
        }

        foreach (var c in s)
        {
            int y = Array.IndexOf(PolishAlphabet, c);
            if (y == -1) result += c;
            else
            {
                int decryptedIndex = aInverse * (y - b + PolishAlphabetClass.PolishLength) % PolishAlphabetClass.PolishLength;
                result += PolishAlphabet[decryptedIndex];
            }
        }

        return result;
    }

    static int NOD(int a, int b)
    {
        while (b != 0) { int r = b; b = a % b; a = r; }
        return a;
    }

    static int ModInverse(int a, int m)
    {
        for (int i = 1; i < m; i++) if ((a * i) % m == 1) return i;
        return -1;
    }
}

public static class Porta
{
    public static readonly char[] PolishAlphabet = PolishAlphabetClass.PolishUp.ToLower().ToCharArray();

    public static string Encrypt(string s)
    {
        string result = "";

        if (s.Length % 2 != 0) s += " ";

        for (int i = 0; i < s.Length; i += 2)
        {
            int idx1 = Array.IndexOf(PolishAlphabet, s[i]);
            int idx2 = Array.IndexOf(PolishAlphabet, s[i + 1]);

            if (idx1 == -1)
            {
                Console.WriteLine($"!!! '{s[i]}' не найден в алфавите");
                idx1 = idx1 == -1 ? Array.IndexOf(PolishAlphabet, "") : idx1;
            }

            if (idx2 == -1)
            {
                Console.WriteLine($"!!! '{s[i + 1]}' не найден в алфавите");
                idx2 = idx2 == -1 ? Array.IndexOf(PolishAlphabet, "") : idx2;
            }

            int idx = idx1 * PolishAlphabet.Length + idx2 + 1;
            result += $"{idx:0000}";
        }

        return result;
    }

    public static string Decrypt(string s)
    {
        string result = "";

        for (int i = 0; i < s.Length / 4; i++)
        {
            string triada = s.Substring(i * 4, 4);

            if (!int.TryParse(triada, out int idx))
            {
                Console.WriteLine($"Некорректная триада '{triada}' на позиции {i * 4}");
                continue;
            }

            idx -= 1;

            if (idx < 0 || idx >= PolishAlphabet.Length * PolishAlphabet.Length)
            {
                Console.WriteLine($"Индекс {idx + 1} вне допустимого диапазона");
                continue;
            }

            result += PolishAlphabet[idx / PolishAlphabet.Length].ToString() + PolishAlphabet[idx % PolishAlphabet.Length].ToString();
        }

        return result;
    }
}