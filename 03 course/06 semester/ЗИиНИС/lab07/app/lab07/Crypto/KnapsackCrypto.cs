using System.Diagnostics;
using System.Numerics;
using System.Text;
using KnapsackLab7Console.MyEncoding;
using KnapsackLab7Console.Models;

namespace KnapsackLab7Console.Crypto
{
    public static class KnapsackCrypto
    {
        public static KnapsackKeyPair GenerateKeys(int z, EncodingMode mode)
        {
            if (mode == EncodingMode.Base64 && z < 6) throw new ArgumentException("Для Base64 должно быть z >= 6.");

            if (mode == EncodingMode.ASCII && z < 8) throw new ArgumentException("Для ASCII должно быть z >= 8.");

            var secret = GenerateSuperIncreasingSequence(z, 100);
            BigInteger sum = secret.Aggregate(BigInteger.Zero, (acc, x) => acc + x);

            BigInteger n = BigIntegerUtils.GenerateRandomBigIntegerGreaterThan(
                sum + 1,
                Math.Max(BigIntegerUtils.GetBitLength(sum) + 2, 111));

            BigInteger a;
            do
            {
                a = BigIntegerUtils.RandomInRange(2, n - 1);
            }
            while (BigInteger.GreatestCommonDivisor(a, n) != 1);

            BigInteger aInverse = BigIntegerUtils.ModInverse(a, n);
            var publicKey = secret.Select(x => (a * x) % n).ToList();

            return new KnapsackKeyPair
            {
                SecretKey = secret,
                PublicKey = publicKey,
                N = n,
                A = a,
                AInverse = aInverse,
                Z = z,
                Mode = mode
            };
        }

        public static EncryptionResult EncryptDecrypt(string input, KnapsackKeyPair keys)
        {
            string prepared = TextEncodingService.PrepareInput(input, keys.Mode);
            List<int[]> vectors = TextEncodingService.EncodeTextToBitVectors(prepared, keys.Mode, keys.Z);

            var swEnc = Stopwatch.StartNew();
            List<BigInteger> cipher = EncryptBlocks(vectors, keys.PublicKey);
            swEnc.Stop();

            var swDec = Stopwatch.StartNew();
            List<int[]> recovered = DecryptBlocks(cipher, keys);
            string decrypted = TextEncodingService.DecodeBitVectorsToText(recovered, keys.Mode, keys.Z);
            swDec.Stop();

            return new EncryptionResult
            {
                CipherBlocks = cipher,
                EncryptTicks = swEnc.ElapsedTicks,
                DecryptTicks = swDec.ElapsedTicks,
                PreparedPlainText = prepared,
                DecryptedText = decrypted
            };
        }

        public static string RunExperiment(string input, EncodingMode mode, IEnumerable<int> zValues)
        {
            var sb = new StringBuilder();
            sb.AppendLine("z\tmode\tencrypt_ms\tdecrypt_ms\tblocks");

            foreach (int z in zValues.Distinct().OrderBy(x => x))
            {
                if (mode == EncodingMode.Base64 && z < 6) continue;
                if (mode == EncodingMode.ASCII && z < 8) continue;

                var keys = GenerateKeys(z, mode);
                string prepared = TextEncodingService.PrepareInput(input, mode);
                var vectors = TextEncodingService.EncodeTextToBitVectors(prepared, mode, z);

                var sw1 = Stopwatch.StartNew();
                var cipher = EncryptBlocks(vectors, keys.PublicKey);
                sw1.Stop();

                var sw2 = Stopwatch.StartNew();
                _ = DecryptBlocks(cipher, keys);
                sw2.Stop();

                sb.AppendLine($"{z}\t{mode}\t{sw1.Elapsed.TotalMilliseconds:F6}\t{sw2.Elapsed.TotalMilliseconds:F6}\t{cipher.Count}");
            }

            return sb.ToString();
        }

        private static List<BigInteger> GenerateSuperIncreasingSequence(int z, int lastBitLength)
        {
            var seq = new List<BigInteger>();
            BigInteger sum = 0;

            for (int i = 0; i < z; i++)
            {
                BigInteger next;

                if (i == z - 1)
                {
                    BigInteger min100Bit = BigInteger.One << (lastBitLength - 1);
                    next = BigInteger.Max(sum + 1, min100Bit) + BigIntegerUtils.RandomNonNegativeBigInteger(16);
                }
                else
                {
                    BigInteger min = sum + 1;
                    BigInteger extra = BigIntegerUtils.RandomNonNegativeBigInteger(Math.Max(8, 12 + i * 2));
                    next = min + extra;
                }

                seq.Add(next);
                sum += next;
            }

            return seq;
        }

        private static List<BigInteger> EncryptBlocks(List<int[]> blocks, List<BigInteger> publicKey)
        {
            var result = new List<BigInteger>();

            foreach (var bits in blocks)
            {
                BigInteger sum = 0;
                for (int i = 0; i < bits.Length; i++)
                {
                    if (bits[i] == 1) sum += publicKey[i];
                }

                result.Add(sum);
            }

            return result;
        }

        private static List<int[]> DecryptBlocks(List<BigInteger> cipherBlocks, KnapsackKeyPair keys)
        {
            var result = new List<int[]>();

            foreach (BigInteger c in cipherBlocks)
            {
                BigInteger s = (c * keys.AInverse) % keys.N;
                int[] bits = SolveSuperIncreasing(s, keys.SecretKey);
                result.Add(bits);
            }

            return result;
        }

        private static int[] SolveSuperIncreasing(BigInteger sum, List<BigInteger> secretKey)
        {
            int[] bits = new int[secretKey.Count];
            BigInteger current = sum;

            for (int i = secretKey.Count - 1; i >= 0; i--)
            {
                if (secretKey[i] <= current)
                {
                    bits[i] = 1;
                    current -= secretKey[i];
                }
                else
                {
                    bits[i] = 0;
                }
            }

            if (current != 0)
                throw new InvalidOperationException("Не удалось решить задачу для сверхвозрастающей последовательности.");

            return bits;
        }
    }
}