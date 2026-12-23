const grpc = require('@grpc/grpc-js')
const protoLoader = require('@grpc/proto-loader')
const path = require('node:path')
const readline = require('node:readline/promises')
const { stdin, stdout } = require('node:process')

const packageDefinition = protoLoader.loadSync(
	path.join(__dirname, 'lab06.proto'),
)
const proto = grpc.loadPackageDefinition(packageDefinition)

const ADDRESSES = {
	1: '127.0.0.1:5184', // gRPCServer01
	2: '127.0.0.1:50051', // gRPCServer02 (Node.js)
}

const tests = [
	['SUM', { x: 1123.32, y: 123 }],
	['SUB', { x: 13.432, y: 35.3 }],
	['MUL', { x: 13, y: 5.4 }],
	['DIV', { x: 1324.3, y: 632.3 }],
	['FACT', { x: 5 }],
	['DIV', { x: 10, y: 0 }], // проверка ошибки деления на ноль
	['FACT', { x: 13 }], // проверка переполнения int32
]

function invoke(client, method, params) {
	return new Promise(resolve => {
		client[method](params, (error, response) => {
			if (error) {
				console.log(
					`${method} ${JSON.stringify(params)}: ошибка ${error.code} — ${error.details}`,
				)
			} else {
				console.log(`${method} ${JSON.stringify(params)}:`, response)
			}

			resolve(error)
		})
	})
}

async function runTests(client) {
	for (const [method, params] of tests) {
		await invoke(client, method, params)
	}
}

async function main() {
	const rl = readline.createInterface({ input: stdin, output: stdout })

	try {
		while (true) {
			console.clear()
			console.log('1 — gRPCServer01 (ASP.NET Core)')
			console.log('2 — gRPCServer02 (Node.js)')
			console.log('0 — Выход')

			const choice = (await rl.question('-> ')).trim()

			if (choice === '0') break
			if (!ADDRESSES[choice]) {
				console.log('Неверный выбор. Введите 1, 2 или 0.')
				continue
			}

			const client = new proto.lab06.Lab06_p(
				ADDRESSES[choice],
				grpc.credentials.createInsecure(),
			)

			console.log(`\nПодключение к ${ADDRESSES[choice]}\n`)
			try {
				await runTests(client)
			} finally {
				client.close()
			}

			await rl.question('')
		}
	} finally {
		rl.close()
	}
}

main().catch(error => {
	console.error('Ошибка клиента:', error.message)
	process.exitCode = 1
})
