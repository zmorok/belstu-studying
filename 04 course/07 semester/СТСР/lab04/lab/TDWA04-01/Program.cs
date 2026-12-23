var builder = WebApplication.CreateBuilder(args);

string? nick = null;
int? port = null;

for (int i = 0; i < args.Length; i++)
{
    if (args[i] == "--Nick" && i + 1 < args.Length) nick = args[++i];
    if (args[i] == "--Port" && i + 1 < args.Length) port = int.Parse(args[++i]);
}

builder.WebHost.UseUrls($"http://localhost:{port}");

var app = builder.Build();

app.MapMethods("/A", [ "GET", "POST", "PUT", "DELETE" ],
    (HttpContext context) =>
    {
        return Results.Json(new
        {
            Nick = nick,
            Method = context.Request.Method
        });
    });

Console.WriteLine($"TDWA04-01 запущен");
Console.WriteLine($"Nick: {nick}");
Console.WriteLine($"Port: {port}");

app.Run();