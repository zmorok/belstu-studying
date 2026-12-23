import http from 'http'

const data = {
	_comment: 'Запрос. Лабораторная работа 8/10',
	x: 10,
	y: 5,
	s: 'Сообщение',
	m: ['a', 'b', 'c'],
	o: {
		surname: 'Иванов',
		name: 'Иван',
	},
}

const jsonData = JSON.stringify(data)

const options = {
	hostname: 'localhost',
	port: 3000,
	path: '/json',
	method: 'POST',
	headers: {
		'Content-Type': 'application/json',
		'Content-Length': Buffer.byteLength(jsonData),
	},
}

const req = http.request(options, res => {
	console.log(`Status code: ${res.statusCode}`)

	let body = ''

	res.on('data', chunk => {
		body += chunk.toString('utf-8')
	})

	res.on('end', () => {
		console.log('Raw response:')
		console.log(body)

		try {
			const parsed = JSON.parse(body)

			console.log('Parsed response:')
			console.log(parsed)
		} catch {
			console.log('Ошибка парсинга JSON')
		}
	})
})

req.on('error', err => {
	console.error('Request error:', err.message)
})

req.write(jsonData)
req.end()
