import http from 'http'

const xmlData = `<?xml version="1.0" encoding="utf-8"?>
<request id="28">
	<x value="1"/>
	<x value="2"/>
	<m value="a"/>
	<m value="b"/>
	<m value="c"/>
</request>`

const options = {
	hostname: 'localhost',
	port: 3000,
	path: '/xml',
	method: 'POST',
	headers: {
		'Content-Type': 'application/xml',
		'Content-Length': Buffer.byteLength(xmlData),
	},
}

const req = http.request(options, res => {
	console.log(`Status code: ${res.statusCode}`)

	let body = ''

	res.on('data', chunk => {
		body += chunk.toString('utf-8')
	})

	res.on('end', () => {
		console.log('Response body:')
		console.log(body)
	})
})

req.on('error', err => {
	console.error('Request error:', err.message)
})

req.write(xmlData)
req.end()
