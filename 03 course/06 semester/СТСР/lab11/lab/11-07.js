const WebSocket = require('ws')

const PORT = 4000
const NOTIFICATIONS = new Set(['A', 'B', 'C'])

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WS-сервер запущен на порту ${PORT}`)
})

wss.on('connection', (ws, req) => {
	const ip = req.socket.remoteAddress
	const port = req.socket.remotePort

	console.log(`[SERVER] Клиент подключён: [${ip}:${port}]`)

	ws.on('message', (message, isBinary) => {
		try {
			if (isBinary) {
				console.log('[SERVER] Получено некорректное бинарное сообщение')
				return
			}

			const data = JSON.parse(message.toString())
			const type = String(data.notification || '').toUpperCase()

			if (!NOTIFICATIONS.has(type)) {
				console.log(`[SERVER] Получено неизвестное уведомление: ${type}`)
				return
			}

			switch (type) {
				case 'A':
					console.log('[SERVER] Получено уведомление типа A')
					break
				case 'B':
					console.log('[SERVER] Получено уведомление типа B')
					break
				case 'C':
					console.log('[SERVER] Получено уведомление типа C')
					break
			}
		} catch (err) {
			console.log(`[SERVER] Ошибка обработки сообщения: ${err.message}`)
		}
	})

	ws.on('close', () => {
		console.log(`[SERVER] Клиент отключён: [${ip}:${port}]`)
	})

	ws.on('error', err => {
		console.error('[SERVER] Ошибка сокета:', err.message)
	})
})
