const { Client } = require('rpc-websockets')

const SERVER_URL = 'ws://localhost:4000'
const LOGIN = 'admin'
const PASSWORD = 'token'

const client = new Client(SERVER_URL)

client.on('open', async () => {
	console.log('[CLIENT-A] Подключение установлено')

	try {
		await client.login({ login: LOGIN, password: PASSWORD })

		const r1 = await client.call('square', [3])
		console.log('square(3) =', r1)

		const r2 = await client.call('square', [5, 4])
		console.log('square(5,4) =', r2)

		const r3 = await client.call('sum', [2])
		console.log('sum(2) =', r3)

		const r4 = await client.call('sum', [2, 4, 6, 8, 10])
		console.log('sum(2,4,6,8,10) =', r4)

		const r5 = await client.call('mul', [3])
		console.log('mul(3) =', r5)

		const r6 = await client.call('mul', [3, 5, 7, 9, 11, 13])
		console.log('mul(3,5,7,9,11,13) =', r6)

		const r7 = await client.call('fib', [1])
		console.log('fib(1) =', r7)

		const r8 = await client.call('fib', [2])
		console.log('fib(2) =', r8)

		const r9 = await client.call('fib', [7])
		console.log('fib(7) =', r9)

		const r10 = await client.call('fact', [0])
		console.log('fact(0) =', r10)

		const r11 = await client.call('fact', [5])
		console.log('fact(5) =', r11)

		const r12 = await client.call('fact', [10])
		console.log('fact(10) =', r12)
	} catch (err) {
		console.error('[CLIENT-A] Ошибка:', err.message)
	} finally {
		client.close()
	}
})

client.on('close', () => {
	console.log('[CLIENT-A] Соединение закрыто')
})

client.on('error', err => {
	console.error('[CLIENT-A] Ошибка сокета:', err.message)
})
