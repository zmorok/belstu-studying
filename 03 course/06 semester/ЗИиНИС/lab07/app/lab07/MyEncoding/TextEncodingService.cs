using System.Text;
using KnapsackLab7Console.Models;

namespace KnapsackLab7Console.MyEncoding
{
    public static class TextEncodingService
    {
        private const string Base64Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

        public static string PrepareInput(string input, EncodingMode mode)
        {
            if (mode == EncodingMode.ASCII)
            {
                if (input.Any(ch => ch > 127))
                    return TransliterationService.TransliterateToAscii(input);

                return input;
            }

            return input;
        }

        public static List<int[]> EncodeTextToBitVectors(string text, EncodingMode mode, int z)
        {
            var result = new List<int[]>();

            if (mode == EncodingMode.ASCII)
            {
                byte[] bytes = Encoding.ASCII.GetBytes(text);
                foreach (byte b in bytes)
                {
                    int[] bits = new int[z];
                    for (int i = 0; i < 8; i++)
                    {
                        bits[z - 8 + i] = (b >> (7 - i)) & 1;
                    }

                    result.Add(bits);
                }
            }
            else
            {
                string base64 = Convert.ToBase64String(Encoding.UTF8.GetBytes(text));

                foreach (char ch in base64)
                {
                    if (ch == '=')
                        continue;

                    int index = Base64Alphabet.IndexOf(ch);
                    if (index < 0)
                        throw new InvalidOperationException($"Недопустимый Base64-символ: {ch}");

                    int[] bits = new int[z];
                    for (int i = 0; i < 6; i++)
                    {
                        bits[z - 6 + i] = (index >> (5 - i)) & 1;
                    }

                    result.Add(bits);
                }

                // сохраняем количество '=' внутри самого текста нельзя,
                // поэтому для краткости считаем, что на дешифровании
                // строка восстанавливается из Base64 без padding.
            }

            return result;
        }

        public static string DecodeBitVectorsToText(List<int[]> blocks, EncodingMode mode, int z)
        {
            if (mode == EncodingMode.ASCII)
            {
                var bytes = new List<byte>();

                foreach (var bits in blocks)
                {
                    int value = 0;
                    for (int i = z - 8; i < z; i++)
                    {
                        value = (value << 1) | bits[i];
                    }

                    bytes.Add((byte)value);
                }

                return Encoding.ASCII.GetString(bytes.ToArray());
            }
            else
            {
                var chars = new List<char>();

                foreach (var bits in blocks)
                {
                    int value = 0;
                    for (int i = z - 6; i < z; i++)
                    {
                        value = (value << 1) | bits[i];
                    }

                    if (value < 0 || value >= Base64Alphabet.Length)
                        throw new InvalidOperationException("Восстановлен некорректный индекс Base64.");

                    chars.Add(Base64Alphabet[value]);
                }

                string base64 = new string(chars.ToArray());

                // восстанавливаем padding
                int padding = (4 - base64.Length % 4) % 4;
                base64 = base64.PadRight(base64.Length + padding, '=');

                byte[] utf8 = Convert.FromBase64String(base64);
                return Encoding.UTF8.GetString(utf8);
            }
        }
    }
}