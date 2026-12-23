const http = require('http')

let fullname = 'Жук Дмитрий Сергеевич'

const server = http.createServer((req, res) => {
	if (req.method === 'GET' && req.url === '/name') {
		res.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8' })
		res.end(fullname)
		return
	}

	res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
	res.end('Not Found')
})

server.listen(5000, () => {
	console.log(`Server running: http://localhost:5000/name`)
})
