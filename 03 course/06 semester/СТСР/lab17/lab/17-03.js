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
const KEY = 'incr'

async function measureTime(operationName, operation) {
	const start = performance.now()
	for (let n = 1; n <= OPERATIONS_COUNT; n++) await operation()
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

		await client.set(KEY, 0)

		const incrTime = await measureTime("incr('incr')", async () => {
			await client.incr(KEY)
		})

		await client.set(KEY, 0)

		const decrTime = await measureTime("decr('incr')", async () => {
			await client.decr(KEY)
		})

		console.log('--------------------------------')
		console.log('Таблица результатов:')
		console.log(`1. incr('incr') | ${incrTime.toFixed(3)} мс`)
		console.log(`2. decr('incr') | ${decrTime.toFixed(3)} мс`)

		const finalValue = await client.get(KEY)
		console.log('--------------------------------')
		console.log(`Итоговое значение ключа "${KEY}": ${finalValue}`)
	} catch (err) {
		console.error('Ошибка:', err.message)
	} finally {
		await client.quit()
	}
})()
