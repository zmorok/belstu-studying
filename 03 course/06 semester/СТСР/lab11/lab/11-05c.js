const { Client } = require('rpc-websockets')

const SERVER_URL = 'ws://localhost:4000'
const LOGIN = 'admin'
const PASSWORD = 'token'

const client = new Client(SERVER_URL)

client.on('open', async () => {
	console.log('[CLIENT-C] Подключение установлено')

	try {
		await client.login({ login: LOGIN, password: PASSWORD })

		const [sqCircle, sqRect, bigMul, fibArr, mul246] = await Promise.all([
			client.call('square', [3]),
			client.call('square', [5, 4]),
			client.call('mul', [3, 5, 7, 9, 11, 13]),
			client.call('fib', [7]),
			client.call('mul', [2, 4, 6]),
		])

		const part1 = await client.call('sum', [sqCircle, sqRect, bigMul])
		const fibSum = await client.call('sum', fibArr)
		const part2 = fibSum * mul246
		const result = part1 + part2

		console.log('square(3) =', sqCircle)
		console.log('square(5,4) =', sqRect)
		console.log('mul(3,5,7,9,11,13) =', bigMul)
		console.log('fib(7) =', fibArr)
		console.log('sum(...fib(7)) =', fibSum)
		console.log('mul(2,4,6) =', mul246)
		console.log(
			'part1 = sum(square(3), square(5,4), mul(3,5,7,9,11,13)) =',
			part1,
		)
		console.log('part2 = sum(...fib(7)) * mul(2,4,6) =', part2)
		console.log('RESULT =', result)
	} catch (err) {
		console.error('[CLIENT-C] Ошибка:', err.message)
	} finally {
		client.close()
	}
})

client.on('close', () => {
	console.log('[CLIENT-C] Соединение закрыто')
})

client.on('error', err => {
	console.error('[CLIENT-C] Ошибка сокета:', err.message)
})
