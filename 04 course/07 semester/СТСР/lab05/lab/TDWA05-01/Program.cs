var builder = WebApplication.CreateBuilder(args);

string? nick = null;
int? port = null;
int? delay = null;

for (int i = 0; i < args.Length; i++)
{
    if (args[i] == "--Nick" && i + 1 < args.Length) nick = args[++i];
    if (args[i] == "--Port" && i + 1 < args.Length) port = int.Parse(args[++i]);
    if (args[i] == "--Delay" && i + 1 < args.Length) delay = int.Parse(args[++i]);
}

builder.WebHost.UseUrls($"http://localhost:{port}");

var app = builder.Build();

app.MapMethods("/A", [ "GET", "POST", "PUT", "DELETE" ],
    async (HttpContext context) =>
    {
        delay ??= 0;

        int requestDelay = context.Request.Method switch
        {
            "GET" => delay.Value / 3,
            "POST" => 2 * delay.Value / 3,
            "PUT" => delay.Value,
            "DELETE" => delay.Value / 4,
            _ => 0
        };

        await Task.Delay(requestDelay);

        return Results.Json(new
        {
            Nick = nick,
            Method = context.Request.Method
        });
    });

Console.WriteLine($"TDWA05-01 запущен");
Console.WriteLine($"Nick:  {nick}");
Console.WriteLine($"Port:  {port}");
Console.WriteLine($"Delay: {delay} мс.");

app.Run();