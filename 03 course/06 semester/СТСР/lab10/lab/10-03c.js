const WebSocket = require('ws')

const WS_URL = 'ws://localhost:5000'
const ws = new WebSocket(WS_URL)

let counter = 0
let sendInterval = null
let stopTimeout = null

function log(message) {
	console.log(`[${new Date().toLocaleTimeString()}] ${message}`)
}

ws.on('open', () => {
	log(`Connected to ${WS_URL}`)

	sendInterval = setInterval(() => {
		counter++
		const message = `10-03c-client message ${counter}`
		log(`Sent: ${message}`)
		ws.send(message)
	}, 3000)

	stopTimeout = setTimeout(() => {
		clearInterval(sendInterval)
		log('Stopping client and closing connection')
		ws.close()
	}, 20000)
})

ws.on('message', data => {
	log(`Received: ${data.toString()}`)
})

ws.on('close', () => {
	log('Connection closed')
	clearInterval(sendInterval)
	clearTimeout(stopTimeout)
})

ws.on('error', err => {
	log(`Error: ${err.message}`)
	clearInterval(sendInterval)
	clearTimeout(stopTimeout)
})
