namespace lab04
{
    public class Rotor
    {
        private const string Alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        
        // проход символа вперёд по ротору
        private readonly int[] forward;

        // проход символа назад по ротору
        private readonly int[] backward;

        public int Position { get; private set; }
        public int StepSize { get; }

        // wiring - проводка символов RotorI, RotorBeta, RotorGamma
        // initialPosition - из начальной настройки
        // stepSize - размер шага (L=3, M=1, R=3)
        public Rotor(string wiring, char initialPosition, int stepSize)
        {
            if (wiring.Length != 26) throw new ArgumentException("Wiring must contain 26 letters.");

            forward = new int[26];
            backward = new int[26];

            for (int i = 0; i < 26; i++)
            {
                int mapped = wiring[i] - 'A';
                forward[i] = mapped;
                backward[mapped] = i;
            }

            Position = Alphabet.IndexOf(initialPosition);
            StepSize = stepSize;
        }

        // поворот ротора на StepSize
        public bool Advance()
        {
            if (StepSize <= 0) return false;

            int old = Position;
            Position = (Position + StepSize) % 26;
            return old + StepSize >= 26;
        }

        // поворот ротора на 1, если правый ротор сделал полный оборот
        public bool AdvanceOnFullTurn()
        {
            int old = Position;
            Position = (Position + 1) % 26;
            return old == 25;
        }

        // проход сигнала вперёд ротора
        public int Forward(int signal)
        {
            int shifted = (signal + Position) % 26;
            int mapped = forward[shifted];
            return (mapped - Position + 26) % 26;
        }

        // проход сигнала взад ротора
        public int Backward(int signal)
        {
            int shifted = (signal + Position) % 26;
            int mapped = backward[shifted];
            return (mapped - Position + 26) % 26;
        }
    }
}
