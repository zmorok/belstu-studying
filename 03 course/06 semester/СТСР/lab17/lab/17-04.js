const { createClient } = require('redis')

const client = createClient({
	socket: {
		host: '127.0.0.1',
		port: 6379,
	},
	username: 'zmorok',
	password: 'Zmorok1234',
})

client.on('error', err => {
	console.error('Redis Client Error:', err.message)
})

const OPERATIONS_COUNT = 10000

async function measureTime(operationName, operation) {
	const start = performance.now()
	for (let n = 1; n <= OPERATIONS_COUNT; n++) await operation(n)
	const end = performance.now()
	const timeMs = end - start
	console.log(`${operationName}: ${timeMs.toFixed(3)} мс`)
	return timeMs
}

;(async () => {
	try {
		await client.connect()

		console.log('Соединение с Redis установлено')
		console.log(`Количество операций: ${OPERATIONS_COUNT}`)
		console.log('--------------------------------')

		const hsetTime = await measureTime(
			'hset(n, \'{id:n,val:"val-n"}\')',
			async n => {
				await client.hSet(String(n), { id: String(n), val: `val-${n}` })
			},
		)

		const hgetTime = await measureTime('hget(n)', async n => {
			await client.hGetAll(String(n))
		})

		console.log('--------------------------------')
		console.log('Таблица результатов:')
		console.log(`1. hset(n, '{id:n,val:"val-n"}') | ${hsetTime.toFixed(3)} мс`)
		console.log(`2. hget(n)                       | ${hgetTime.toFixed(3)} мс`)
	} catch (err) {
		console.error('Ошибка:', err.message)
	} finally {
		await client.quit()
	}
})()
