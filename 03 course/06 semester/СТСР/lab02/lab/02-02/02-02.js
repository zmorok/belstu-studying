const http = require('http')
const fs = require('fs')
const path = require('path')

const server = http.createServer((request, response) => {
	if (request.method === 'GET' && request.url === '/png') {
		const filePath = path.join(__dirname, 'pic.png')

		fs.readFile(filePath, (err, data) => {
			if (err) {
				response.writeHead(500, { 'Content-Type': 'text/plain' })
				response.end('Ошибка чтения pic.png')
				return
			}

			response.writeHead(200, { 'Content-Type': 'image/png' })
			response.end(data)
		})

		return
	}

	response.writeHead(404, { 'Content-Type': 'text/plain' })
	response.end('Not Found')
})

server.listen(5000, () => {
	console.log(`Server running: http://localhost:5000/png`)
})
