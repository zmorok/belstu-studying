using System.Text;

namespace lab03
{
    public static class Route
    {
        public static int Rows = 5;
        public static int Cols = 6;
        private const char Pad = ' ';

        public static string Encrypt(string s)
        {
            if (Rows <= 0 || Cols <= 0) throw new Exception("Rows/Cols должны быть > 0");

            int size = Rows * Cols;

            StringBuilder outp = new StringBuilder();

            for (int blockStart = 0; blockStart < s.Length; blockStart += size)
            {
                string block = s.Substring(blockStart, Math.Min(size, s.Length - blockStart));
                if (block.Length < size) block = block.PadRight(size, Pad);

                char[,] table = new char[Rows, Cols];

                int k = 0;

                // запись по столбцам
                for (int c = 0; c < Cols; c++) for (int r = 0; r < Rows; r++) table[r, c] = block[k++];
                    
                // считывание по строкам
                for (int r = 0; r < Rows; r++) for (int c = 0; c < Cols; c++) outp.Append(table[r, c]);
            }

            return outp.ToString();
        }

        public static string Decrypt(string s)
        {
            if (Rows <= 0 || Cols <= 0) throw new Exception("Rows/Cols должны быть > 0");

            int size = Rows * Cols;
            StringBuilder outp = new StringBuilder();

            for (int blockStart = 0; blockStart < s.Length; blockStart += size)
            {
                string block = s.Substring(blockStart, Math.Min(size, s.Length - blockStart));
                if (block.Length < size) block = block.PadRight(size, Pad);

                char[,] table = new char[Rows, Cols];

                int k = 0;
                
                // запись по строкам
                for (int r = 0; r < Rows; r++) for (int c = 0; c < Cols; c++) table[r, c] = block[k++];
                
                // считывание по столбцам
                for (int c = 0; c < Cols; c++) for (int r = 0; r < Rows; r++) outp.Append(table[r, c]);
            }

            return outp.ToString();
        }
    }
}
