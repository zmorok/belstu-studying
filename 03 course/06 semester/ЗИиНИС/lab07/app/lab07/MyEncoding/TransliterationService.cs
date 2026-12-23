using System.Text;

namespace KnapsackLab7Console.MyEncoding
{
    public static class TransliterationService
    {
        public static string TransliterateToAscii(string text)
        {
            var map = new Dictionary<char, string>
            {
                ['А'] = "A",
                ['а'] = "a",
                ['Б'] = "B",
                ['б'] = "b",
                ['В'] = "V",
                ['в'] = "v",
                ['Г'] = "G",
                ['г'] = "g",
                ['Д'] = "D",
                ['д'] = "d",
                ['Е'] = "E",
                ['е'] = "e",
                ['Ё'] = "E",
                ['ё'] = "e",
                ['Ж'] = "Zh",
                ['ж'] = "zh",
                ['З'] = "Z",
                ['з'] = "z",
                ['И'] = "I",
                ['и'] = "i",
                ['Й'] = "Y",
                ['й'] = "y",
                ['К'] = "K",
                ['к'] = "k",
                ['Л'] = "L",
                ['л'] = "l",
                ['М'] = "M",
                ['м'] = "m",
                ['Н'] = "N",
                ['н'] = "n",
                ['О'] = "O",
                ['о'] = "o",
                ['П'] = "P",
                ['п'] = "p",
                ['Р'] = "R",
                ['р'] = "r",
                ['С'] = "S",
                ['с'] = "s",
                ['Т'] = "T",
                ['т'] = "t",
                ['У'] = "U",
                ['у'] = "u",
                ['Ф'] = "F",
                ['ф'] = "f",
                ['Х'] = "Kh",
                ['х'] = "kh",
                ['Ц'] = "Ts",
                ['ц'] = "ts",
                ['Ч'] = "Ch",
                ['ч'] = "ch",
                ['Ш'] = "Sh",
                ['ш'] = "sh",
                ['Щ'] = "Sch",
                ['щ'] = "sch",
                ['Ъ'] = "",
                ['ъ'] = "",
                ['Ы'] = "Y",
                ['ы'] = "y",
                ['Ь'] = "",
                ['ь'] = "",
                ['Э'] = "E",
                ['э'] = "e",
                ['Ю'] = "Yu",
                ['ю'] = "yu",
                ['Я'] = "Ya",
                ['я'] = "ya"
            };

            var sb = new StringBuilder();

            foreach (char ch in text)
            {
                if (map.TryGetValue(ch, out string? value))
                    sb.Append(value);
                else if (ch <= 127)
                    sb.Append(ch);
                else
                    sb.Append('?');
            }

            return sb.ToString();
        }
    }
}