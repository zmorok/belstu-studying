const net = require('net')

const HOST = '127.0.0.1'
const PORTS = [40000, 50000]

let nextClientId = 1

function createTcpServer(port) {
	const server = net.createServer(cs => {
		const clientId = nextClientId++
		const prefix = `[PORT ${port}] [CLIENT ${clientId}:{${cs.remoteAddress}:${cs.remotePort}}]`

		console.log(`${prefix} Подключился.`)

		let buffer = Buffer.alloc(0)
		let receivedCount = 0

		cs.on('data', data => {
			buffer = Buffer.concat([buffer, data])

			const number = buffer.readInt32LE(0)
			buffer = buffer.subarray(4)

			receivedCount++

			console.log(`${prefix} Получено число #${receivedCount}: ${number}`)

			const response = `ECHO: ${number}\n`
			cs.write(response)

			console.log(`${prefix} Отправлено клиенту: ${response.trim()}`)
		})

		cs.on('end', () => {
			console.log(`${prefix} Клиент завершил соединение`)
		})

		cs.on('close', () => {
			console.log(`${prefix} Соединение закрыто`)
		})

		cs.on('error', error => {
			console.log(`${prefix} Ошибка сокета: ${error.message}`)
		})
	})

	server.on('error', error => {
		console.log(`[PORT ${port}] Ошибка сервера: ${error.message}`)
	})

	server.listen(port, HOST, () => {
		console.log(`[SERVER] TCP-сервер слушает ${HOST}:${port}`)
	})

	return server
}

for (const port of PORTS) {
	createTcpServer(port)
}
