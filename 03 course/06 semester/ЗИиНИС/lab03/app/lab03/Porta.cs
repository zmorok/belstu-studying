namespace lab03
{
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
}
