using ApiGateway;
using Ocelot.Configuration;
using Ocelot.DependencyInjection;
using Ocelot.Middleware;
using Ocelot.ServiceDiscovery.Providers;
using Ocelot.Values;
using System.Diagnostics;

var builder = WebApplication.CreateBuilder(args);
var mode = (builder.Configuration["mode"] ?? "roundrobin").ToLowerInvariant();
builder.Configuration.AddJsonFile($"ocelot.{mode}.json", optional: false);
builder.Services.AddOcelot(builder.Configuration)
    .AddCustomLoadBalancer<WeightedLoadBalancer>(
        (DownstreamRoute route, IServiceDiscoveryProvider serviceDiscoveryProvider) =>
        {
            var hosts = route.DownstreamAddresses
                .Select(address => new ServiceHostAndPort(address.Host, address.Port))
                .ToList();

            return new WeightedLoadBalancer(hosts);
        });

var app = builder.Build();

Stopwatch sw = new();

app.Use(async (context, next) =>
{
    Console.WriteLine(new string('=', 100));
    Console.WriteLine($"Клиент:           {context.Connection.RemoteIpAddress}:");
    Console.WriteLine($"Метод:            {context.Request.Method}");
    Console.WriteLine($"URI:              {context.Request.Path}");

    sw.Restart();
    await next();
    sw.Stop();

    Console.WriteLine($"Перенаправлен:    {context.Items.DownstreamRequest()?.ToUri()}");
    Console.WriteLine($"Время обработки:  {sw.ElapsedMilliseconds} мс");
    Console.WriteLine(new string('=', 100));
    Console.WriteLine();
});

Console.WriteLine($"API Gateway запущен");
Console.WriteLine($"Режим: {mode}");

await app.UseOcelot();

app.Run();