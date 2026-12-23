using gRPCServer01.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddGrpc();

var app = builder.Build();

app.MapGrpcService<Lab06_Service>();
app.MapGet("/", () => "Communication with gRPC endpoints must be made through a gRPC client."
                       + " To learn how to create a client,"
                       + " visit: https://go.microsoft.com/fwlink/?linkid=2086909");

app.Run();
