using System.Numerics;

namespace KnapsackLab7Console.Models
{
    public sealed class EncryptionResult
    {
        public List<BigInteger> CipherBlocks { get; init; } = new();
        public long EncryptTicks { get; init; }
        public long DecryptTicks { get; init; }
        public string PreparedPlainText { get; init; } = string.Empty;
        public string DecryptedText { get; init; } = string.Empty;
    }
}