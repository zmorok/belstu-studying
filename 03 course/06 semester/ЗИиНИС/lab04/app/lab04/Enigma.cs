using System.Text;

namespace lab04
{
    public class Enigma
    {
        private const string RotorI     = "EKMFLGDQVZNTOWYHXUSPAIBRCJ";
        private const string RotorBeta  = "LEYJVCNIXWPBQMDRTAKZGFUHOS";
        private const string RotorGamma = "FSOKANUERHMBTIYCWLQPZXVGJD";

        private const string Alphabet   = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        private const string ReflectorB = "YRUHQSLDPXNGOKMIEBFZCWVJAT";

        private readonly Rotor left;
        private readonly Rotor middle;
        private readonly Rotor right;

        public Enigma(string initialPositions, int leftStep, int middleStep, int rightStep)
        {
           
            left = new Rotor(RotorI, initialPositions[0], leftStep);
            middle = new Rotor(RotorBeta, initialPositions[1], middleStep);
            right = new Rotor(RotorGamma, initialPositions[2], rightStep);
        }

        public string Encrypt(string text)
        {
            var sb = new StringBuilder();

            foreach (char raw in text)
            {
                if (raw < 'A' || raw > 'Z') continue;

                // прокрут роторов перед шифрованием
                // StepRotors();
                right.Advance();
                middle.Advance();
                left.Advance();

                int signal = raw - 'A';

                signal = right.Forward(signal);
                signal = middle.Forward(signal);
                signal = left.Forward(signal);

                signal = ReflectorB[signal] - 'A';

                signal = left.Backward(signal);
                signal = middle.Backward(signal);
                signal = right.Backward(signal);

                sb.Append(Alphabet[signal]);
            }

            return sb.ToString();
        }

        public string Decrypt(string text)
        {
            return Encrypt(text);
        }

        private void StepRotors()
        {
            // если step == 0, ротор смещается на 1 только при полном обороте правого ротора

            bool rightFullTurn = right.StepSize == 0 ? false : right.Advance();

            bool middleFullTurn;
            if (middle.StepSize == 0) middleFullTurn = rightFullTurn && middle.AdvanceOnFullTurn();
            else middleFullTurn = middle.Advance();

            if (left.StepSize == 0) { if (middleFullTurn) left.AdvanceOnFullTurn(); }
            else left.Advance();
            
        }
        
    }
}
