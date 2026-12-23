import http from 'http'

const x = 10
const y = 5
const s = 'hello'

const postData = new URLSearchParams({
	x: String(x),
	y: String(y),
	s,
}).toString()

const options = {
	hostname: 'localhost',
	port: 3000,
	path: '/post',
	method: 'POST',
	headers: {
		'Content-Type': 'application/x-www-form-urlencoded',
		'Content-Length': Buffer.byteLength(postData),
	},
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

req.write(postData)
req.end()
