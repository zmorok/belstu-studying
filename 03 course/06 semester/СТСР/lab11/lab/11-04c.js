const WebSocket = require('ws')

const SERVER_URL = 'ws://localhost:4000'
const clientName = process.argv[2]

if (!clientName) {
	console.error('Использование: node client.js <client_name>')
	process.exit(1)
}

const ws = new WebSocket(SERVER_URL)

ws.on('open', () => {
	console.log(`[CLIENT ${clientName}] Подключение к серверу установлено`)

	const request = {
		client: clientName,
		timestamp: new Date().toISOString(),
	}

	console.log(`[CLIENT ${clientName}] Отправка:`, request)
	ws.send(JSON.stringify(request))
})

ws.on('message', message => {
	try {
		const response = JSON.parse(message.toString())
		console.log(`[CLIENT ${clientName}] Ответ сервера:`, response)
	} catch (err) {
		console.log(
			`[CLIENT ${clientName}] Получено не-JSON сообщение: ${message.toString()}`,
		)
	} finally {
		ws.close()
	}
})

ws.on('close', () => {
	console.log(`[CLIENT ${clientName}] Соединение закрыто`)
})

ws.on('error', err => {
	console.error(`[CLIENT ${clientName}] Ошибка:`, err.message)
})
