const { createClient } = require('redis')

const connectionOptions = {
	socket: {
		host: '127.0.0.1',
		port: 6379,
	},
	username: 'zmorok',
	password: 'Zmorok1234',
}

const publisher = createClient(connectionOptions)
const subscriber = createClient(connectionOptions)

publisher.on('error', err => {
	console.error('Publisher Redis Client Error:', err.message)
})

subscriber.on('error', err => {
	console.error('Subscriber Redis Client Error:', err.message)
})
;(async () => {
	try {
		await publisher.connect()
		await subscriber.connect()

		console.log('Publisher подключён к Redis')
		console.log('Subscriber подключён к Redis')

		const channel = 'notifications'

		await subscriber.subscribe(channel, message => {
			console.log(
				`Subscriber получил сообщение из канала "${channel}": ${message}`,
			)
		})

		console.log(`Subscriber подписался на канал "${channel}"`)

		await publisher.publish(channel, 'Сообщение 1')
		await publisher.publish(channel, 'Сообщение 2')
		await publisher.publish(channel, 'Сообщение 3')

		setTimeout(async () => {
			await subscriber.unsubscribe(channel)

			console.log(`Subscriber отписался от канала "${channel}"`)

			await publisher.quit()
			await subscriber.quit()

			console.log('Соединения закрыты')
		}, 1000)
	} catch (err) {
		console.error('Ошибка:', err.message)

		await publisher.quit()
		await subscriber.quit()
	}
})()
