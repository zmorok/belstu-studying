const WebSocket = require('ws')

const SERVER_URL = 'ws://localhost:4000'
const EVENT_NAME = (process.argv[2] || '').toUpperCase()

if (!['A', 'B', 'C'].includes(EVENT_NAME)) {
	console.error('Использование: node 11-06c.js <A|B|C>')
	process.exit(1)
}

const ws = new WebSocket(SERVER_URL)

ws.on('open', () => {
	console.log(`[CLIENT-${EVENT_NAME}] Подключение к серверу установлено`)

	ws.send(
		JSON.stringify({
			action: 'subscribe',
			event: EVENT_NAME,
		}),
	)
})

ws.on('message', message => {
	try {
		const data = JSON.parse(message.toString())

		if (data.type === 'subscribed') {
			console.log(
				`[CLIENT-${EVENT_NAME}] Подписка на событие ${data.event} выполнена`,
			)
			return
		}

		if (data.type === 'event' && data.event === EVENT_NAME) {
			console.log(
				`[CLIENT-${EVENT_NAME}] Наступило событие ${data.event} в ${data.timestamp}`,
			)
			return
		}

		if (data.type === 'error') {
			console.log(`[CLIENT-${EVENT_NAME}] Ошибка: ${data.message}`)
		}
	} catch (err) {
		console.log(
			`[CLIENT-${EVENT_NAME}] Получено сообщение: ${message.toString()}`,
		)
	}
})

ws.on('close', () => {
	console.log(`[CLIENT-${EVENT_NAME}] Соединение закрыто`)
})

ws.on('error', err => {
	console.error(`[CLIENT-${EVENT_NAME}] Ошибка сокета:`, err.message)
})
