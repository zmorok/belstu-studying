const WebSocket = require('ws')

const SERVER_URL = 'ws://localhost:4000'

const ws = new WebSocket(SERVER_URL)

ws.on('open', () => {
	console.log(`[CLIENT ${process.pid}] Подключение к серверу установлено`)
})

ws.on('message', message => {
	console.log(
		`[CLIENT ${process.pid}] Получено сообщение: ${message.toString()}`,
	)
})

ws.on('ping', () => {
	console.log(`[CLIENT ${process.pid}] Получен ping от сервера`)
})

ws.on('pong', () => {
	console.log(`[CLIENT ${process.pid}] Получен pong от сервера`)
})

ws.on('close', () => {
	console.log(`[CLIENT ${process.pid}] Соединение закрыто`)
})

ws.on('error', err => {
	console.error(`[CLIENT ${process.pid}] Ошибка:`, err.message)
})
