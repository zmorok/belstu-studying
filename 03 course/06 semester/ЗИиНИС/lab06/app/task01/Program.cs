class Program
{
    static void Main(string[] args)
    {
        long x = 12345;
        long a = 421;
        long c = 1663;
        long m = 7875;

        var lcg = new LinearCongruentialGenerator(x, a, c, m);

        Console.WriteLine("Введите число первых элементов ПСП");
        Console.WriteLine("на основе линейного конгруэнтного генератора: ");
        int N = read();
        

        Console.WriteLine("Линейный конгруэнтный генератор ПСП");
        Console.WriteLine($"Первые {N} псевдослучайных чисел:\n");

        for (int i = 1; i <= N; i++)
        {
            string index = i.ToString().PadLeft(N.ToString().Length, '0');
            Console.WriteLine($"{index}: {lcg.Next()}");
            //if (i % 10 == 0)
            //{
            //    Console.ReadKey();
            //    Console.Clear();
            //    Console.WriteLine($"Следующие значения с {i + 1} по {i + 10:");
            //}
        }
    }

    private static int read()
    {
        while (true)
        {
            string? s = Console.ReadLine();
            if (int.TryParse(s, out int value)) return value;
            Console.Write("Ошибка ввода. Введите целое число: ");
        }
    }
}

class LinearCongruentialGenerator
{
    private readonly long A;
    private readonly long C;
    private readonly long N;
    private long current;

    public LinearCongruentialGenerator(long seed, long a, long c, long n)
    {
        if (n <= 0) throw new ArgumentException("Модуль m должен быть больше 0.");

        A = a;
        C = c;
        N = n;
        current = seed % n;

        if (current < 0) current += n;
    }

    // X(n+1) = (a * X(n) + c) mod m
    public long Next()
    {
        current = (A * current + C) % N;
        return current;
    }
}