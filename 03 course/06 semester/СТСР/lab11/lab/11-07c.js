const WebSocket = require('ws')
const readline = require('readline')

const SERVER_URL = 'ws://localhost:4000'
const NOTIFICATIONS = new Set(['A', 'B', 'C'])

const rl = readline.createInterface({
	input: process.stdin,
	output: process.stdout,
})

rl.setPrompt('-> ')

function refreshPrompt() {
	rl.prompt(true)
}

const ws = new WebSocket(SERVER_URL)

ws.on('open', () => {
	console.log('[CLIENT] Подключение к серверу установлено')
	console.log('[CLIENT] Вводите A, B или C для отправки уведомления серверу')
	refreshPrompt()
})

ws.on('message', message => {
	console.log(`[CLIENT] Получено сообщение от сервера: ${message.toString()}`)
	refreshPrompt()
})

ws.on('close', () => {
	console.log('[CLIENT] Соединение закрыто')
	process.exit(0)
})

ws.on('error', err => {
	console.error('[CLIENT] Ошибка сокета:', err.message)
	process.exit(1)
})

rl.on('line', input => {
	const command = input.trim().toUpperCase()

	if (!NOTIFICATIONS.has(command)) {
		console.log('[CLIENT] Допустимые уведомления: A, B, C')
		refreshPrompt()
		return
	}

	ws.send(
		JSON.stringify({
			notification: command,
			timestamp: new Date().toISOString(),
		}),
	)

	console.log(`[CLIENT] Уведомление ${command} отправлено серверу`)
	refreshPrompt()
})
