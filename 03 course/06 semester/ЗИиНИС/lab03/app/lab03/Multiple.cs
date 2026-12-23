using System.Text;

namespace lab03
{
    public static class Multiple
    {
        public static string Key1 = "Dmitrij".ToLower();      // имя
        public static string Key2 = "Żuk".ToLower();          // фамилия

        private const char Pad = ' ';

        public static string Encrypt(string s)
        {
            if (string.IsNullOrWhiteSpace(Key1) || string.IsNullOrWhiteSpace(Key2)) throw new Exception("Ключи не должны быть пустыми");

            int Rows = Key1.Length;
            int Cols = Key2.Length;
            int blockSize = Rows * Cols;

            // перестановки по строкам и столбцам
            int[] rowPerm = GetKey(Key1);
            int[] colPerm = GetKey(Key2);

            StringBuilder outp = new StringBuilder();

            for (int blockStart = 0; blockStart < s.Length; blockStart += blockSize)
            {
                string block = s.Substring(blockStart, Math.Min(blockSize, s.Length - blockStart));
                if (block.Length < blockSize) block = block.PadRight(blockSize, Pad);

                // запись по строкам
                char[,] table = new char[Rows, Cols];
                int k = 0;
                for (int r = 0; r < Rows; r++) for (int c = 0; c < Cols; c++) table[r, c] = block[k++];

                // перестановка строк по Key1
                // в rowPerm по индексу новой строки newR лежит номер старой строки, которая станет новой
                char[,] afterRows = new char[Rows, Cols];
                for (int newR = 0; newR < Rows; newR++)
                    for (int c = 0; c < Cols; c++) afterRows[newR, c] = table[rowPerm[newR], c];


                // перестановка столбцов по Key2
                // в colPerm по индексу нового столбца newC лежит номер старого столбца, который станет новым
                char[,] afterCols = new char[Rows, Cols];
                for (int newC = 0; newC < Cols; newC++)
                    for (int r = 0; r < Rows; r++) afterCols[r, newC] = afterRows[r, colPerm[newC]];

                // считывание по столбцам
                for (int c = 0; c < Cols; c++) for (int r = 0; r < Rows; r++) outp.Append(afterCols[r, c]);
            }

            return outp.ToString();
        }

        public static string Decrypt(string s)
        {
            if (string.IsNullOrWhiteSpace(Key1) || string.IsNullOrWhiteSpace(Key2)) throw new Exception("Ключи не должны быть пустыми");

            int Rows = Key1.Length;
            int Cols = Key2.Length;
            int blockSize = Rows * Cols;

            // перестановки по строкам и столбцам
            int[] rowPerm = GetKey(Key1);
            int[] colPerm = GetKey(Key2);

            // обратные перестановки
            int[] invRowPerm = GetKeyInvert(rowPerm);
            int[] invColPerm = GetKeyInvert(colPerm);

            // если длина не кратна блоку, то добиваем пробелами
            if (s.Length % blockSize != 0) s = s.PadRight(((s.Length / blockSize) + 1) * blockSize, Pad);

            StringBuilder outp = new StringBuilder();

            for (int blockStart = 0; blockStart < s.Length; blockStart += blockSize)
            {
                string block = s.Substring(blockStart, blockSize);

                // запись по столбцам
                char[,] table = new char[Rows, Cols];
                int k = 0;
                for (int c = 0; c < Cols; c++) for (int r = 0; r < Rows; r++) table[r, c] = block[k++];

                // откат перестановки столбцов (обратная к Key2)
                // в invColPerm по номеру текущего столбца oldC лежит номер старого, до шифрования, столбца
                char[,] beforeCols = new char[Rows, Cols];
                for (int oldC = 0; oldC < Cols; oldC++)
                    for (int r = 0; r < Rows; r++) beforeCols[r, oldC] = table[r, invColPerm[oldC]];


                // откат перестановки строк (обратная к Key1)
                // в invRowPerm по номеру текущей строки oldR лежит номер старой, до шифрования, строки
                char[,] beforeRows = new char[Rows, Cols];
                for (int oldR = 0; oldR < Rows; oldR++)
                    for (int c = 0; c < Cols; c++) beforeRows[oldR, c] = beforeCols[invRowPerm[oldR], c];

                // считывание по строкам
                for (int r = 0; r < Rows; r++) for (int c = 0; c < Cols; c++) outp.Append(beforeRows[r, c]);
            }

            return outp.ToString();
        }


        private static int[] GetKey(string key)
        {
            // сортировка по символу, а потом по индексу символ
            var indexed = key
                .Select((ch, idx) => new { ch, idx })
                .OrderBy(x => x.ch)
                .ThenBy(x => x.idx)
                .ToArray();

            int[] perm = new int[key.Length];
            for (int i = 0; i < indexed.Length; i++) perm[i] = indexed[i].idx;

            return perm;
        }

        private static int[] GetKeyInvert(int[] perm)
        {
            int[] inv = new int[perm.Length];
            for (int newPos = 0; newPos < perm.Length; newPos++)
            {
                int oldIndex = perm[newPos];    // получили значение из перестановки
                inv[oldIndex] = newPos;         // по индексу полученного значения записываем другое
            }
            return inv;
        }
    }
}
