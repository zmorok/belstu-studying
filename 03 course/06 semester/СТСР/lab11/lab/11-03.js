const WebSocket = require('ws')

const PORT = 4000
const BROADCAST_INTERVAL = 15 * 1000
const PING_INTERVAL = 5 * 1000

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WebSocket-сервер запущен на порту ${PORT}`)
})

let messageCounter = 0

// при pong считаем соединение живым
function heartbeat() {
	this.isAlive = true
}

wss.on('connection', (ws, req) => {
	ws.isAlive = true
	ws.on('pong', heartbeat)

	console.log(
		`[SERVER] Подключён клиент: ${req.socket.remoteAddress}:${req.socket.remotePort}`,
	)
	console.log(`[SERVER] Текущее число подключений: ${wss.clients.size}`)

	ws.on('close', () => {
		console.log('[SERVER] Клиент отключён')
		console.log(`[SERVER] Текущее число подключений: ${wss.clients.size}`)
	})

	ws.on('error', err => {
		console.error('[SERVER] Ошибка сокета:', err.message)
	})
})

// рассылка всем клиентам каждые 15 секунд
setInterval(() => {
	messageCounter++
	const text = `11-03-server: ${messageCounter}`

	let sentCount = 0

	wss.clients.forEach(client => {
		if (client.readyState === WebSocket.OPEN) {
			client.send(text)
			sentCount++
		}
	})

	console.log(
		`[SERVER] Отправлено сообщение "${text}" для ${sentCount} клиент(ов)`,
	)
}, BROADCAST_INTERVAL)

// проверка соединений ping/pong каждые 5 секунд
setInterval(() => {
	let aliveCount = 0

	wss.clients.forEach(ws => {
		if (ws.isAlive === false) {
			console.log('[SERVER] Обнаружено неработоспособное соединение. Закрытие.')
			return ws.terminate()
		}

		ws.isAlive = false
		ws.ping()

		// этот клиент пока считался живым до следующей проверки
		aliveCount++
	})

	console.log(`[SERVER] Количество работоспособных соединений: ${aliveCount}`)
}, PING_INTERVAL)
