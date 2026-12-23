const WebSocket = require('ws')

const PORT = 5000
let clientCounter = 0

function log(message) {
	console.log(`[${new Date().toLocaleTimeString()}] ${message}`)
}

const wss = new WebSocket.Server({ port: PORT }, () => {
	log(`Broadcast WS-server started on ws://localhost:${PORT}`)
})

wss.on('connection', (ws, req) => {
	const clientId = ++clientCounter
	const clientIp = req.socket.remoteAddress
	const clientPort = req.socket.remotePort
	const clientName = `client#${clientId} ${clientIp}:${clientPort}`

	ws.clientId = clientId

	log(`Connected: ${clientName}`)

	const connectMessage = `SERVER: ${clientName} connected. Active clients: ${wss.clients.size}`
	broadcast(connectMessage)

	ws.on('message', message => {
		const text = message.toString()
		log(`Received from ${clientName}: ${text}`)

		const broadcastMessage = `Broadcast from client#${clientId}: ${text}`
		broadcast(broadcastMessage)
	})

	ws.on('close', () => {
		log(`Disconnected: ${clientName}`)
		broadcast(
			`SERVER: client#${clientId} disconnected. Active clients: ${wss.clients.size}`,
		)
	})

	ws.on('error', err => {
		log(`Error for ${clientName}: ${err.message}`)
	})
})

function broadcast(message) {
	log(`Broadcast: ${message}`)

	wss.clients.forEach(client => {
		if (client.readyState === WebSocket.OPEN) {
			client.send(message)
		}
	})
}
