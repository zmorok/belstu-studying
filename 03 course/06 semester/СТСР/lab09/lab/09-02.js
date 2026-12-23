const http = require('http')

const x = 10
const y = 3

const options = {
	hostname: 'localhost',
	port: 3000,
	path: `/parameter?x=${x}&y=${y}`,
	method: 'GET',
}

const req = http.request(options, res => {
	console.log(`Status code: ${res.statusCode}`)

	let data = ''

	res.on('data', chunk => {
		data += chunk.toString('utf-8')
	})

	res.on('end', () => {
		console.log('Response body:')
		console.log(data)
	})
})

req.on('error', err => {
	console.error('Request error:', err.message)
})

req.end()
