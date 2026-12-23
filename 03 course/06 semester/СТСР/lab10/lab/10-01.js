const http = require('http')
const fs = require('fs')
const path = require('path')
const WebSocket = require('ws')

const HTTP_PORT = 3000
const WS_PORT = 4000

function log(message) {
	console.log(`[${new Date().toLocaleTimeString()}] ${message}`)
}

// HTTP
const httpServer = http.createServer((req, res) => {
	if (req.method === 'GET' && req.url === '/start') {
		const filePath = path.join(__dirname, 'static', 'index.html')

		fs.readFile(filePath, 'utf-8', (err, html) => {
			if (err) {
				res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' })
				res.end('Ошибка чтения HTML-файла')
				return
			}

			res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(html)
		})

		return
	}

	res.writeHead(400, { 'Content-Type': 'text/plain; charset=utf-8' })
	res.end('400 Bad Request')
})

httpServer.listen(HTTP_PORT, () => {
	log(`HTTP-server on http://localhost:${HTTP_PORT}`)
})

// WS
const wsServer = new WebSocket.Server({ port: WS_PORT }, () => {
	log(`WS-server on ws://localhost:${WS_PORT}`)
})

wsServer.on('connection', (ws, req) => {
	const clientIp = req.socket.remoteAddress
	const clientPort = req.socket.remotePort

	log(`WS клиент подключился: ${clientIp}:${clientPort}`)

	let lastClientNumber = 0
	let serverMessageCounter = 0

	const sendInterval = setInterval(() => {
		if (ws.readyState === WebSocket.OPEN) {
			serverMessageCounter++

			const responseMessage = `10-01-server: ${lastClientNumber}->${serverMessageCounter}`
			log(`Отправлено клиенту ${clientIp}:${clientPort}: ${responseMessage}`)
			ws.send(responseMessage)
		}
	}, 5000)

	ws.on('message', message => {
		const text = message.toString()
		log(`Принято от клиента ${clientIp}:${clientPort}: ${text}`)

		const match = text.match(/client:\s*(\d+)/i)
		if (match) {
			lastClientNumber = Number(match[1])
		}
	})

	ws.on('close', () => {
		log(`WS клиент отключился: ${clientIp}:${clientPort}`)
		clearInterval(sendInterval)
	})

	ws.on('error', err => {
		log(`WS error у клиента ${clientIp}:${clientPort}: ${err.message}`)
		clearInterval(sendInterval)
	})
})
