using Grpc.Core;
using Grpc.Net.Client;
using Lab06;
using Microsoft.AspNetCore.Hosting.Server;

internal class Program
{
    private static readonly Dictionary<string, string> Servers = new()
    {
        ["1"] = "http://localhost:5184",  // gRPCServer01
        ["2"] = "http://localhost:50051"  // gRPCServer02
    };

    private static void Main(string[] args)
    {
        while (true)
        {
            Console.WriteLine("1 — gRPCServer01 (ASP.NET Core)");
            Console.WriteLine("2 — gRPCServer02 (Node.js)");
            Console.WriteLine("0 — Выход");
            Console.Write("-> ");

            string? choice = Console.ReadLine()?.Trim();
            if (choice is null or "0") break;

            if (!Servers.TryGetValue(choice, out string? address))
            {
                Console.WriteLine("Неверный выбор. Введите 1, 2 или 0.");
                continue;
            }

            Console.WriteLine($"\nПодключение к {address}\n");
            using var channel = GrpcChannel.ForAddress(address);
            var client = new Lab06_p.Lab06_pClient(channel);
            try
            {
                resParams_2_double resSUM = client.SUM(new reqParams_2_double { X = 2.324, Y = 123.4 });
                resParams_2_double resSUB = client.SUB(new reqParams_2_double { X = 2132.324, Y = 133.4 });
                resParams_2_double resMUL = client.MUL(new reqParams_2_double { X = 2.324, Y = 123.4 });
                resParams_2_double resDIV = client.DIV(new reqParams_2_double { X = 2321.324, Y = 14.30 });
                Console.WriteLine($"SUM = {resSUM.Z}\n"
                                + $"SUB = {resSUB.Z}\n"
                                + $"MUL = {resMUL.Z}\n"
                                + $"DIV = {resDIV.Z}\n");

                resParams_2_double resDIVwithZero = client.DIV(new reqParams_2_double { X = 2.324, Y = 0f });
            }
            catch (RpcException ex)
            {
                Console.WriteLine($"Status: {ex.StatusCode}, Message: {ex.Status.Detail}\n");
            }

            try
            {
                resParam_1_int resFACT = client.FACT(new reqParam_1_int { X = 7 });
                Console.WriteLine($"FACT = {resFACT.Y}\n");

                resParam_1_int resFACToverflow = client.FACT(new reqParam_1_int { X = 1234234 });
            }
            catch (RpcException ex)
            {
                Console.WriteLine($"Status: {ex.StatusCode}, Message: {ex.Status.Detail}\n");
            }
            Console.ReadKey();
            Console.Clear();
        }
    }
}