using Ocelot.Errors;
using Ocelot.LoadBalancer.Errors;
using Ocelot.LoadBalancer.Interfaces;
using Ocelot.Responses;
using Ocelot.Values;

namespace ApiGateway;

public class WeightedLoadBalancer(List<ServiceHostAndPort> services) : ILoadBalancer
{
    private readonly List<ServiceHostAndPort> services = services;
    private int position;
    private readonly int[] sequence = { 0, 0, 0, 0, 0, 1, 1, 1, 2, 2 };

    public string Type => nameof(WeightedLoadBalancer);

    public Task<Response<ServiceHostAndPort>> LeaseAsync(HttpContext context)
    {
        if (services.Count == 0)
        {
            return Task.FromResult<Response<ServiceHostAndPort>>(
                new ErrorResponse<ServiceHostAndPort>(new List<Error>
                {
                    new ServicesAreEmptyError("No downstream services configured")
                }));
        }
        else
        {
            var selected = services[sequence[position]];
            position = (position + 1) % sequence.Length;
            return Task.FromResult<Response<ServiceHostAndPort>>(new OkResponse<ServiceHostAndPort>(selected));
        }
    }

    public void Release(ServiceHostAndPort hostAndPort)
    {
    }
}