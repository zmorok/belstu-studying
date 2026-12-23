const http = require('http')

const options = {
	hostname: 'localhost',
	port: 5000,
	path: '/subscribe',
	method: 'GET',
	headers: { Accept: 'text/event-stream' },
}

const req = http.request(options, res => {
	console.log(`SSE client connected. HTTP status: ${res.statusCode}`)
	res.setEncoding('utf8')

	let buffer = ''
	res.on('data', chunk => {
		buffer += chunk
		const events = buffer.split('\n\n')
		buffer = events.pop()

		for (const rawEvent of events) {
			const lines = rawEvent.split('\n')
			const event =
				lines
					.find(line => line.startsWith('event:'))
					?.slice(6)
					.trim() || 'message'
			const data =
				lines
					.find(line => line.startsWith('data:'))
					?.slice(5)
					.trim() || ''
			console.log(`[${event}] ${data}`)
		}
	})
})

req.on('error', error => console.error('SSE client error:', error.message))
req.end()
