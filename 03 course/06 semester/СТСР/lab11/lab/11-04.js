const WebSocket = require('ws')

const PORT = 4000
let messageCounter = 0

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WS-сервер запущен на порту ${PORT}`)
})

wss.on('connection', (ws, req) => {
	console.log(`[SERVER] Клиент подключён: ${req.socket.remoteAddress}`)

	ws.on('message', message => {
		try {
			const data = JSON.parse(message.toString())

			if (
				typeof data.client !== 'string' ||
				data.client.trim() === '' ||
				typeof data.timestamp === 'undefined'
			) {
				ws.send(
					JSON.stringify({
						error: 'Некорректный формат. Ожидается {client:x, timestamp:t}',
					}),
				)
				return
			}

			messageCounter++

			const response = {
				server: messageCounter,
				client: data.client,
				timestamp: data.timestamp,
			}

			console.log('[SERVER] Получено:', data)
			console.log('[SERVER] Отправлено:', response)

			ws.send(JSON.stringify(response))
		} catch (err) {
			ws.send(
				JSON.stringify({
					error: `Ошибка обработки сообщения: ${err.message}`,
				}),
			)
		}
	})

	ws.on('close', () => {
		console.log('[SERVER] Клиент отключён')
	})

	ws.on('error', err => {
		console.error('[SERVER] Ошибка сокета:', err.message)
	})
})
