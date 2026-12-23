const net = require('net')

const PORT = 5000
const HOST = '127.0.0.1'

const client = new net.Socket()

client.connect(PORT, HOST, () => {
	console.log('Подключено к серверу')

	client.write('Привет, сервер от 13-02.js')
})

client.setEncoding('utf8')

client.on('data', data => {
	console.log('Ответ сервера:', data.trim())
	client.destroy()
})

client.on('close', () => {
	console.log('Соединение закрыто')
})

client.on('error', e => {
	console.log('Ошибка клиента:', e.message)
})
