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

    private static void Main()
    {
        while (true)
        {
            Console.WriteLine("Меню:");
            Console.WriteLine("1 — НОД 2 или 3 чисел");
            Console.WriteLine("2 — Поиск простых чисел");
            Console.WriteLine("3 — Каноническое разложение");
            Console.WriteLine("0 — Выход");
            Console.Write("Выберите пункт: ");
            int n = read();
            if (n == 0) return;
            if (n == 1) FINDNOD();
            else if (n == 2) PRIMES();
            else if (n == 3) KANON();
            else Console.WriteLine("Неверный пункт меню.\n");
        }
    }

    private static void FINDNOD()
    {
        Console.Write("Выберите 2 или 3 числа для нахождения НОД: ");
        int count = read();

        if (count != 2 && count != 3)
        {
            Console.WriteLine("Нужно ввести 2 или 3.\n");
            return;
        }

        Console.Write("Введите число a: ");
        int a = read();
        Console.Write("Введите число b: ");
        int b = read();

        if (count == 2)
        {
            int g = NOD(a, b);
            Console.WriteLine($"НОД {a} и {b} = {g}\n");
            return;
        }

        Console.Write("Введите число c: ");
        int c = read();

        int g3 = NOD(NOD(a, b), c);
        Console.WriteLine($"НОД {a}, {b}, {c} = {g3}\n");
    }

    private static int NOD(int a, int b)
    {
        while (b != 0)
        {
            int r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    private static void PRIMES()
    {
        Console.WriteLine("Поиск простых чисел:");
        Console.WriteLine("1 — все простые <= N");
        Console.WriteLine("2 — все простые в диапазоне [L, R]");
        Console.Write("Выберите режим: ");

        int mode = read();

        if (mode == 1)
        {
            Console.Write("Введите N: ");
            int n = read();
            if (n < 2)
            {
                Console.WriteLine("Для N < 2 простых чисел нет.\n");
                return;
            }

            var primes = Resheto(n);
            Console.WriteLine($"Найдено {primes.Count} простых чисел.");
            Console.WriteLine($"По формуле n/ln(n): {Math.Floor(n/Math.Log(n))}\n");

            if (primes.Count == 0) return;
            Console.WriteLine(string.Join(", ", primes));
            Console.WriteLine();

            Console.WriteLine($"Найдено {primes.Count} простых чисел.");
            Console.WriteLine($"По формуле n/ln(n): {Math.Floor(n / Math.Log(n))}\n");
        }
        else if (mode == 2)
        {
            Console.Write("Введите L: ");
            int l = read();
            Console.Write("Введите R: ");
            int r = read();

            if (r < 2 || l > r)
            {
                Console.WriteLine("Некорректный диапазон.\n");
                return;
            }
            l = Math.Max(l, 2);

            var primesAll = Resheto(r);
            var primesRange = primesAll.FindAll(p => p >= l);

            Console.WriteLine($"Найдено {primesRange.Count} простых чисел.");
            Console.WriteLine($"По формуле R/ln(R) - L/ln(L): {Math.Floor((r / Math.Log(r)) - (l / Math.Log(l)))}\n");

            if (primesRange.Count == 0) return;
            Console.WriteLine(string.Join(", ", primesRange));
            Console.WriteLine();

            Console.WriteLine($"Найдено {primesRange.Count} простых чисел.");
            Console.WriteLine($"По формуле R/ln(R) - L/ln(L): {Math.Floor((r / Math.Log(r)) - (l / Math.Log(l)))}\n");
        }
        else Console.WriteLine("Неверный режим.\n");
    }

    private static List<int> Resheto(int n)
    {
        bool[] isPrime = new bool[n + 1];
        Array.Fill(isPrime, true);

        if (n >= 0) isPrime[0] = false;
        if (n >= 1) isPrime[1] = false;

        int limit = (int)Math.Sqrt(n);

        for (int p = 2; p <= limit; p++)
        {
            if (!isPrime[p]) continue;

            for (int x = p * p; x <= n; x += p) isPrime[x] = false;
        }

        var primes = new List<int>();
        for (int i = 2; i <= n; i++) if (isPrime[i]) primes.Add(i);

        return primes;
    }

    private static void KANON()
    {
        Console.Write("Введите число для канонического разложения: ");
        int chislo = read();

        List<int> mnoz = FINDKANON(chislo);

        Console.Write($"Каноническое разложение числа {chislo} = ");
        Console.WriteLine(string.Join(" * ", mnoz));
        Console.WriteLine();
    }

    private static List<int> FINDKANON(int chislo)
    {
        List<int> mnoz = [];
        for (int i = 2; i <= Math.Sqrt(chislo); i++)
        {
            while (chislo % i == 0)
            {
                mnoz.Add(i);
                chislo /= i;
            }
        }

        if (chislo != 1) mnoz.Add(chislo);


        return mnoz;
    }
}