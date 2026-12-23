const http = require('http')
const fs = require('fs')
const path = require('path')

const fullname = 'Жук Дмитрий Сергеевич'

const server = http.createServer((request, response) => {
	if (request.method === 'GET' && request.url === '/xmlhttprequest') {
		const filePath = path.join(__dirname, 'xmlhttprequest.html')

		fs.readFile(filePath, 'utf8', (err, html) => {
			if (err) {
				response.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' })
				response.end('Ошибка чтения xmlhttprequest.html')
				return
			}

			response.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			response.end(html)
		})
		return
	}

	if (request.method === 'GET' && request.url === '/api/name') {
		response.writeHead(200, { 'Content-Type': 'text/plain; charset=utf-8' })
		response.end(fullname)
		return
	}

	response.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
	response.end('Not Found')
})

server.listen(5000, () => {
	console.log(`Open: http://localhost:5000/xmlhttprequest`)
})
