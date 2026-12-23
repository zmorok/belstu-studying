const net = require('net')

const HOST = '127.0.0.1'

const port = Number(process.argv[2])

if (!Number.isInteger(port) || port < 1 || port > 65535) {
	console.log('Ошибка: укажите корректный номер порта.')
	console.log('Пример запуска: node 13-08.js [40000 | 50000]')
	process.exit(1)
}

const client = new net.Socket()

let x = 1
let timer = null
let stop = null

client.connect(port, HOST, () => {
	console.log(`Клиент подключился к серверу ${HOST}:${port}`)

	timer = setInterval(() => {
		const buffer = Buffer.alloc(4)

		buffer.writeInt32LE(x, 0)

		client.write(buffer)

		console.log(`Отправлено число X = ${x}`)

		x++
	}, 1000)

	stop = setTimeout(() => {
		clearInterval(timer)
		client.end()
	}, 20000)
})

client.setEncoding('utf8')

client.on('data', data => {
	console.log('Получено от сервера:', data.trim())
})

client.on('close', () => {
	console.log('Соединение закрыто')

	if (timer) {
		clearInterval(timer)
	}
	if (stop) {
		clearTimeout(stop)
	}
})

client.on('error', error => {
	console.log('Ошибка клиента:', error.message)

	if (timer) {
		clearInterval(timer)
	}
	if (stop) {
		clearTimeout(stop)
	}
})
