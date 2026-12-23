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

		// set
		const setTime = await measureTime('set(n, "setn")', async n => {
			await client.set(String(n), `set${n}`)
		})

		// get
		const getTime = await measureTime('get(n)', async n => {
			await client.get(String(n))
		})

		// del
		const delTime = await measureTime('del(n)', async n => {
			await client.del(String(n))
		})

		console.log('--------------------------------')
		console.log('Таблица результатов:')
		console.log(`1. set(n, "setn") | ${setTime.toFixed(3)} мс`)
		console.log(`2. get(n)         | ${getTime.toFixed(3)} мс`)
		console.log(`3. del(n)         | ${delTime.toFixed(3)} мс`)
	} catch (err) {
		console.error('Ошибка:', err.message)
	} finally {
		await client.quit()
	}
})()
