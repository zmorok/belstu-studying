using System.Numerics;

namespace KnapsackLab7Console.Models
{
    public sealed class KnapsackKeyPair
    {
        public List<BigInteger> SecretKey { get; init; } = new();
        public List<BigInteger> PublicKey { get; init; } = new();
        public BigInteger N { get; init; }
        public BigInteger A { get; init; }
        public BigInteger AInverse { get; init; }
        public int Z { get; init; }
        public EncodingMode Mode { get; init; }
    }
}