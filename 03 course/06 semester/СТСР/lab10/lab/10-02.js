const WebSocket = require('ws')

const WS_URL = 'ws://localhost:4000'

const ws = new WebSocket(WS_URL)

let clientCounter = 0
let sendInterval = null
let stopTimeout = null

function log(message) {
	console.log(`[${new Date().toLocaleTimeString()}] ${message}`)
}

ws.on('open', () => {
	log(`Подключён к ${WS_URL}`)

	sendInterval = setInterval(() => {
		clientCounter++
		const msg = `10-02-client: ${clientCounter}`
		log(`Отправлено серверу: ${msg}`)
		ws.send(msg)
	}, 3000)

	stopTimeout = setTimeout(() => {
		clearInterval(sendInterval)
		log('25 секунд прошло. Отправка отменена.')
		ws.close()
	}, 25000)
})

ws.on('message', data => {
	log(`Принято от сервера: ${data.toString()}`)
})

ws.on('close', () => {
	log('Соединение закрыто')
	clearInterval(sendInterval)
	clearTimeout(stopTimeout)
})

ws.on('error', err => {
	log(`Error: ${err.message}`)
	clearInterval(sendInterval)
	clearTimeout(stopTimeout)
})
