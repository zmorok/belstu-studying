const upd = require('dgram')

const HOST = '127.0.0.1'
const PORT = 5000

const client = upd.createSocket('udp4')

const messageText = 'Hello UDP server from 13-10.js'
const message = Buffer.from(messageText, 'utf8')

let timer = null

client.send(message, PORT, HOST, error => {
	if (error) {
		console.log('Ошибка отправки сообщения:', error.message)
		client.close()
		return
	}

	console.log(`Отправлено серверу: ${messageText}`)

	timer = setTimeout(() => {
		console.log('Ответ от сервера не получен. Завершение работы клиента.')
		client.close()
	}, 5000)
})

client.on('message', (m, info) => {
	const response = m.toString('utf8')

	console.log(`Получено от сервера ${info.address}:${info.port}: ${response}`)

	clearTimeout(timer)
	client.close()
})

client.on('error', error => {
	console.log('Ошибка UDP-клиента:', error.message)
	client.close()
})
