const { Client } = require('rpc-websockets')

const SERVER_URL = 'ws://localhost:4000'
const LOGIN = 'admin'
const PASSWORD = 'token'

const client = new Client(SERVER_URL)

client.on('open', async () => {
	console.log('[CLIENT-B] Подключение установлено')

	try {
		await client.login({ login: LOGIN, password: PASSWORD })

		const jobs = [
			client.call('square', [3]).then(v => console.log('square(3) =', v)),
			client.call('square', [5, 4]).then(v => console.log('square(5,4) =', v)),

			client.call('sum', [2]).then(v => console.log('sum(2) =', v)),
			client
				.call('sum', [2, 4, 6, 8, 10])
				.then(v => console.log('sum(2,4,6,8,10) =', v)),

			client.call('mul', [3]).then(v => console.log('mul(3) =', v)),
			client
				.call('mul', [3, 5, 7, 9, 11, 13])
				.then(v => console.log('mul(3,5,7,9,11,13) =', v)),

			client.call('fib', [1]).then(v => console.log('fib(1) =', v)),
			client.call('fib', [2]).then(v => console.log('fib(2) =', v)),
			client.call('fib', [7]).then(v => console.log('fib(7) =', v)),

			client.call('fact', [0]).then(v => console.log('fact(0) =', v)),
			client.call('fact', [5]).then(v => console.log('fact(5) =', v)),
			client.call('fact', [10]).then(v => console.log('fact(10) =', v)),
		]

		await Promise.all(jobs)
	} catch (err) {
		console.error('[CLIENT-B] Ошибка:', err.message)
	} finally {
		client.close()
	}
})

client.on('close', () => {
	console.log('[CLIENT-B] Соединение закрыто')
})

client.on('error', err => {
	console.error('[CLIENT-B] Ошибка сокета:', err.message)
})
