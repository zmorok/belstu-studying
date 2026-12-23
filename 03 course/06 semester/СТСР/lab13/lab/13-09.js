const upd = require('dgram')

const HOST = '127.0.0.1'
const PORT = 5000

const server = upd.createSocket('udp4')

server.on('message', (m, info) => {
	const text = m.toString('utf8').trim()

	console.log(`Получено от клиента ${info.address}:${info.port}: ${text}`)

	const response = Buffer.from(`ECHO: ${text}`, 'utf8')

	server.send(response, info.port, info.address, error => {
		if (error) {
			console.log('Ошибка отправки ответа:', error.m)
			return
		}

		console.log(
			`Отправлено клиенту ${info.address}:${info.port}: ECHO: ${text}`,
		)
	})
})

server.on('listening', () => {
	console.log(
		`UDP-сервер 13-09 запущен на ${server.address().address}:${server.address().port}`,
	)
})

server.on('error', error => {
	console.log('Ошибка UDP-сервера:', error.m)
	server.close()
})

server.bind(PORT, HOST)
