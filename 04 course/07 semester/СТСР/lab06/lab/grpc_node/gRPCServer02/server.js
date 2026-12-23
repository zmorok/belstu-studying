const grpc = require('@grpc/grpc-js')
const protoLoader = require('@grpc/proto-loader')
const path = require('path')

const packageDefinition = protoLoader.loadSync(
	path.join(__dirname, 'lab06.proto'),
	{ defaults: true },
)
const proto = grpc.loadPackageDefinition(packageDefinition)
const service = proto.lab06.Lab06_p

const server = new grpc.Server()

const grpc_exception = (code, msg) => {
	console.log(`Exception: code - ${code}, message - ${msg}`)
	return { code, details: msg }
}

const methods = {
	SUM(call, callback) {
		const { x, y } = call.request
		callback(null, { x, y, z: x + y })
	},

	SUB(call, callback) {
		const { x, y } = call.request
		callback(null, { x, y, z: x - y })
	},

	MUL(call, callback) {
		const { x, y } = call.request
		callback(null, { x, y, z: x * y })
	},

	DIV(call, callback) {
		const { x, y } = call.request

		if (y === 0) {
			return callback(
				grpc_exception(grpc.status.INVALID_ARGUMENT, 'Деление на ноль'),
			)
		}

		callback(null, { x, y, z: x / y })
	},

	FACT(call, callback) {
		const { x } = call.request

		if (x < 0) {
			return callback(
				grpc_exception(
					grpc.status.INVALID_ARGUMENT,
					'Факториал отрицательного числа',
				),
			)
		}

		let result = 1

		for (let i = 2; i <= x; i++) {
			if (result > 2147483647 / i) {
				return callback(
					grpc_exception(grpc.status.OUT_OF_RANGE, 'Переполнение int32'),
				)
			}

			result *= i
		}

		callback(null, { x, y: result })
	},
}

server.addService(service.service, methods)

server.bindAsync(
	'127.0.0.1:50051',
	grpc.ServerCredentials.createInsecure(),
	(error, port) => {
		if (error) {
			console.error(error)
			return
		}

		console.log(`gRPC сервер запущен на порту ${port}`)
	},
)
