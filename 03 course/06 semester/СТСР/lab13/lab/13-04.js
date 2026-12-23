const net = require('net')

const HOST = '127.0.0.1'
const PORT = 5000

const client = new net.Socket()

let counter = 1
let sendTimer = null
let stopTimer = null

client.connect(PORT, HOST, () => {
	console.log('Клиент 13-04 подключился к серверу')

	sendTimer = setInterval(() => {
		const number = counter

		const buffer = Buffer.alloc(4)
		buffer.writeInt32LE(number, 0)

		client.write(buffer)

		console.log('Отправлено число:', number)

		counter++
	}, 1000)

	stopTimer = setTimeout(() => {
		console.log('Прошло 20 секунд. Клиент завершает работу.')

		clearInterval(sendTimer)
		client.end()
	}, 20000)
})

client.setEncoding('utf8')

client.on('data', data => {
	console.log('Получено от сервера:', data.trim())
})

client.on('close', () => {
	console.log('Соединение закрыто')

	if (sendTimer) clearInterval(sendTimer)
	if (stopTimer) clearTimeout(stopTimer)
})

client.on('error', error => {
	console.log('Ошибка клиента:', error.message)

	if (sendTimer) clearInterval(sendTimer)
	if (stopTimer) clearTimeout(stopTimer)
})
