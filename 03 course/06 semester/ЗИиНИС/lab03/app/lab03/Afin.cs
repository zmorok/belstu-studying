namespace lab03
{
    public static class Afin
    {
        public static readonly char[] PolishAlphabet = PolishAlphabetClass.PolishUp.ToLower().ToCharArray();
        public static int a = 6;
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
}
