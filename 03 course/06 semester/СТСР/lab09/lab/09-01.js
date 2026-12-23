const http = require('http')

let options = {
	host: 'localhost',
	path: '/connection',
	port: 3000,
	method: 'GET',
}

const req = http.request(options, res => {
	console.log('method = ', req.method)
	console.log('response:', res.statusCode)
	console.log('statusMessage:', res.statusMessage)
	console.log('socket.remoteAddress:', res.socket.remoteAddress)
	console.log('res.socket.remotePort:', res.socket.remotePort)
	console.log('res.headers:', res.headers)

	let data = ''
	res.on('data', chunk => {
		console.log('data: body =', (data += chunk.toString('utf8')))
	})
	res.on('end', () => {
		console.log('end: body =', data)
	})
})

req.on('error', e => {
	console.log('error:', e.message)
})
req.end()
