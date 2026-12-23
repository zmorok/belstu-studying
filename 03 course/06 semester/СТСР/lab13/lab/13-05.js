const net = require('net')

const HOST = '127.0.0.1'
const PORT = 5000

let nextClientId = 1

const server = net.createServer(cs => {
	const clientId = nextClientId++
	const prefix = `[CLIENT ${clientId}:{${cs.remoteAddress}:${cs.remotePort}}]`

	console.log(`${prefix} Подключился.`)

	let sum = 0
	let buffer = Buffer.alloc(0)
	let receivedCount = 0

	const timer = setInterval(() => {
		const message = `SUM: ${sum}\n`

		cs.write(message)

		console.log(`${prefix} Отправлена промежуточная сумма: ${sum}`)
	}, 5000)

	cs.on('data', data => {
		console.log(`${prefix} Получено байт: ${data.length}`)

		buffer = Buffer.concat([buffer, data])

		while (buffer.length >= 4) {
			const number = buffer.readInt32LE(0)
			buffer = buffer.subarray(4)

			receivedCount++
			sum += number

			console.log(`${prefix} Получено число #${receivedCount}: ${number}`)
			console.log(`${prefix} Текущая сумма: ${sum}`)
		}

		if (buffer.length > 0) {
			console.log(`${prefix} В буфере осталось неполных байт: ${buffer.length}`)
		}
	})

	cs.on('end', () => {
		console.log(`${prefix} Клиент завершил соединение`)
		clearInterval(timer)
	})

	cs.on('close', () => {
		console.log(`${prefix} Соединение закрыто`)
		clearInterval(timer)
	})

	cs.on('error', error => {
		console.log(`${prefix} Ошибка сокета: ${error.message}`)
		clearInterval(timer)
	})
})

server.on('error', error => {
	console.log(`[SERVER] Ошибка сервера: ${error.message}`)
})

server.listen(PORT, HOST, () => {
	console.log(`[SERVER] TCP-сервер 13-05 запущен на ${HOST}:${PORT}`)
	console.log('[SERVER] Ожидание подключений клиентов...')
})
