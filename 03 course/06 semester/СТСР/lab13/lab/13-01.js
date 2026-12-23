const net = require('net')

const PORT = 5000
const HOST = '127.0.0.1'

const server = net.createServer(cs => {
	console.log('Клиент подключился:', cs.remoteAddress, cs.remotePort)

	cs.setEncoding('utf8')

	cs.on('data', data => {
		const message = data.trim()

		console.log('Получено от клиента:', message)

		const response = `ECHO: ${message}\n`
		cs.write(response)
	})

	cs.on('end', () => {
		console.log('Клиент отключился')
	})

	cs.on('error', e => {
		console.log('Ошибка сокета:', e.message)
	})
})

server.on('error', e => {
	console.log('Ошибка сервера:', e.message)
})

server.listen(PORT, HOST, () => {
	console.log(`TCP-сервер запущен на ${HOST}:${PORT}`)
})
