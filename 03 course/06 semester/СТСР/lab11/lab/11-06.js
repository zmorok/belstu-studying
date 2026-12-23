const WebSocket = require('ws')
const readline = require('readline')

const PORT = 4000
const EVENTS = new Set(['A', 'B', 'C'])

const rl = readline.createInterface({
	input: process.stdin,
	output: process.stdout,
})

rl.setPrompt('-> ')

function refreshPrompt() {
	rl.prompt(true)
}

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WS-сервер запущен на порту ${PORT}`)
	console.log('[SERVER] Введите в консоль A, B или C для генерации события')
	refreshPrompt()
})

wss.on('connection', (ws, req) => {
	ws.subscriptions = new Set()

	console.log(
		`[SERVER] Клиент подключён [${req.socket.remoteAddress}:${req.socket.remotePort}]`,
	)
	refreshPrompt()

	ws.on('message', (message, isBinary) => {
		try {
			if (isBinary) {
				ws.send(
					JSON.stringify({
						type: 'error',
						message: 'Ожидается текстовое JSON-сообщение',
					}),
				)
				refreshPrompt()
				return
			}

			const data = JSON.parse(message.toString())

			if (data.action === 'subscribe') {
				const eventName = String(data.event || '').toUpperCase()

				if (!EVENTS.has(eventName)) {
					ws.send(
						JSON.stringify({
							type: 'error',
							message: `Неизвестное событие: ${eventName}`,
						}),
					)
					refreshPrompt()
					return
				}

				ws.subscriptions.add(eventName)

				ws.send(
					JSON.stringify({
						type: 'subscribed',
						event: eventName,
						message: `Подписка на событие ${eventName} оформлена`,
					}),
				)

				console.log(`[SERVER] Клиент подписан на событие ${eventName}`)
				refreshPrompt()
				return
			}

			if (data.action === 'unsubscribe') {
				const eventName = String(data.event || '').toUpperCase()

				ws.subscriptions.delete(eventName)

				ws.send(
					JSON.stringify({
						type: 'unsubscribed',
						event: eventName,
						message: `Подписка на событие ${eventName} отменена`,
					}),
				)

				console.log(`[SERVER] Клиент отписан от события ${eventName}`)
				refreshPrompt()
				return
			}

			ws.send(
				JSON.stringify({
					type: 'error',
					message: 'Неизвестное действие',
				}),
			)
			refreshPrompt()
		} catch (err) {
			ws.send(
				JSON.stringify({
					type: 'error',
					message: `Ошибка обработки сообщения: ${err.message}`,
				}),
			)
			refreshPrompt()
		}
	})

	ws.on('close', () => {
		console.log(
			`[SERVER] Клиент отключён [${req.socket.remoteAddress}:${req.socket.remotePort}]`,
		)
		refreshPrompt()
	})

	ws.on('error', err => {
		console.error('[SERVER] Ошибка сокета:', err.message)
		refreshPrompt()
	})
})

function publishEvent(eventName) {
	let delivered = 0

	wss.clients.forEach(client => {
		if (
			client.readyState === WebSocket.OPEN &&
			client.subscriptions &&
			client.subscriptions.has(eventName)
		) {
			client.send(
				JSON.stringify({
					type: 'event',
					event: eventName,
					timestamp: new Date().toISOString(),
				}),
			)
			delivered++
		}
	})

	console.log(
		`[SERVER] Событие ${eventName} сгенерировано, уведомлено клиентов: ${delivered}`,
	)
}

rl.on('line', input => {
	const command = input.trim().toUpperCase()

	if (EVENTS.has(command)) {
		publishEvent(command)
	} else {
		console.log('[SERVER] Допустимые команды: A, B, C')
	}

	refreshPrompt()
})
