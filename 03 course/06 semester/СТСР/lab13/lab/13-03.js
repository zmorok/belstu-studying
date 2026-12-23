const net = require('net')

const HOST = '127.0.0.1'
const PORT = 5000

const server = net.createServer(cs => {
	console.log('Клиент подключился:', cs.remoteAddress, cs.remotePort)

	let sum = 0
	let buffer = Buffer.alloc(0)

	const timer = setInterval(() => {
		const response = `SUM: ${sum}\n`
		cs.write(response)
		console.log('Отправлена промежуточная сумма:', sum)
	}, 5000)

	cs.on('data', data => {
		buffer = Buffer.concat([buffer, data])

		while (buffer.length >= 4) {
			const number = buffer.readInt32LE(0)
			buffer = buffer.subarray(4)

			sum += number

			console.log('Получено число:', number)
			console.log('Текущая сумма:', sum)
		}
	})

	cs.on('end', () => {
		console.log('Клиент отключился')
		clearInterval(timer)
	})

	cs.on('close', () => {
		clearInterval(timer)
	})

	cs.on('error', e => {
		console.log('Ошибка сокета:', e.message)
		clearInterval(timer)
	})
})

server.on('error', e => {
	console.log('Ошибка сервера:', e.message)
})

server.listen(PORT, HOST, () => {
	console.log(`TCP-сервер 13-03 запущен на ${HOST}:${PORT}`)
})
