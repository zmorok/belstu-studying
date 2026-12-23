using System.Numerics;
using System.Security.Cryptography;

namespace KnapsackLab7Console.Crypto
{
    public static class BigIntegerUtils
    {
        public static BigInteger ModInverse(BigInteger a, BigInteger mod)
        {
            var (g, x, _) = ExtendedGcd(a, mod);
            if (g != 1)
                throw new InvalidOperationException("Обратный элемент не существует.");

            return (x % mod + mod) % mod;
        }

        public static (BigInteger g, BigInteger x, BigInteger y) ExtendedGcd(BigInteger a, BigInteger b)
        {
            if (b == 0)
                return (a, 1, 0);

            var (g, x1, y1) = ExtendedGcd(b, a % b);
            return (g, y1, x1 - (a / b) * y1);
        }

        public static BigInteger GenerateRandomBigIntegerGreaterThan(BigInteger minValue, int bitLength)
        {
            while (true)
            {
                BigInteger candidate = RandomPositiveBigInteger(bitLength);
                if (candidate > minValue)
                    return candidate;
            }
        }

        public static BigInteger RandomInRange(BigInteger minInclusive, BigInteger maxInclusive)
        {
            if (minInclusive > maxInclusive)
                throw new ArgumentException("minInclusive > maxInclusive");

            BigInteger range = maxInclusive - minInclusive + 1;
            int byteCount = range.ToByteArray(isUnsigned: true, isBigEndian: true).Length;
            byte[] bytes = new byte[byteCount];

            while (true)
            {
                RandomNumberGenerator.Fill(bytes);
                BigInteger value = new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
                if (value < range)
                    return minInclusive + value;
            }
        }

        public static BigInteger RandomPositiveBigInteger(int bitLength)
        {
            int byteLength = (bitLength + 7) / 8;
            byte[] bytes = new byte[byteLength];
            RandomNumberGenerator.Fill(bytes);

            int highestBitIndex = (bitLength - 1) % 8;
            bytes[0] |= (byte)(1 << highestBitIndex);

            return new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
        }

        public static BigInteger RandomNonNegativeBigInteger(int bitLength)
        {
            int byteLength = (bitLength + 7) / 8;
            byte[] bytes = new byte[byteLength];
            RandomNumberGenerator.Fill(bytes);
            return new BigInteger(bytes, isUnsigned: true, isBigEndian: true);
        }

        public static int GetBitLength(BigInteger value)
        {
            if (value < 0) value = BigInteger.Abs(value);
            if (value == 0) return 1;

            byte[] bytes = value.ToByteArray(isUnsigned: true, isBigEndian: true);
            byte first = bytes[0];
            int bits = (bytes.Length - 1) * 8;
            int msb = 0;

            while (first > 0)
            {
                msb++;
                first >>= 1;
            }

            return bits + msb;
        }
    }
}