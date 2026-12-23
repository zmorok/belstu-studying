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
;(async () => {
	try {
		await client.connect()

		const result = await client.ping()

		console.log('Соединение с Redis установлено')
		console.log('Ответ Redis:', result)
	} catch (err) {
		console.error('Ошибка подключения к Redis:', err.message)
	} finally {
		await client.quit()
	}
})()
