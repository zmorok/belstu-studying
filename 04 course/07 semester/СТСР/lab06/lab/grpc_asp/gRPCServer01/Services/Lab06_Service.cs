using Grpc.Core;
using Lab06;

namespace gRPCServer01.Services
{
    public class Lab06_Service : Lab06_p.Lab06_pBase
    {
        private readonly ILogger<Lab06_Service> _logger;
        public Lab06_Service(ILogger<Lab06_Service> logger)
        {
            _logger = logger;
        }

        public override Task<resParams_2_double> SUM (reqParams_2_double req, ServerCallContext ctx)
        {
            return Task.FromResult(new resParams_2_double { Z = req.X + req.Y });
        }

        public override Task<resParams_2_double> SUB(reqParams_2_double req, ServerCallContext ctx)
        {
            return Task.FromResult(new resParams_2_double { Z = req.X - req.Y });
        }

        public override Task<resParams_2_double> MUL(reqParams_2_double req, ServerCallContext ctx)
        {
            return Task.FromResult(new resParams_2_double { Z = req.X * req.Y });
        }

        public override Task<resParams_2_double> DIV(reqParams_2_double req, ServerCallContext ctx)
        {
            if (req.Y == 0) throw new RpcException(new Status(StatusCode.InvalidArgument, $"{req.Y} = 0"));
            return Task.FromResult(new resParams_2_double{ Z = req.X / req.Y });
        }

        public override Task<resParam_1_int> FACT(reqParam_1_int req, ServerCallContext ctx)
        {
            if (req.X < 0) throw new RpcException(new Status(StatusCode.InvalidArgument, $"{req.X} < 0"));
         
            int result;
            try
            {
                result = Factorial(req.X);
            }
            catch (OverflowException)
            {
                throw new RpcException(new Status(StatusCode.InvalidArgument, $"{req.X}! is too much for int32"));
            }
            return Task.FromResult(new resParam_1_int { Y = result });
        }

        int Factorial(int x)
        {
            int result = 1;
            checked // автоматически выкидывает OverflowException при переполнении
            {
                for (int i = 2; i <= x; i++) result *= i;
            }
            return result;
        }
    }
}
