using Ocelot.DependencyInjection;
using Ocelot.Middleware;
using System.Diagnostics;

var builder = WebApplication.CreateBuilder(args);

builder.Configuration.AddJsonFile("ocelot.json", optional: false, reloadOnChange: true);
builder.Services.AddOcelot(builder.Configuration);

builder.WebHost.UseUrls("http://localhost:5000");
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

await app.UseOcelot();

app.Run();