var http = require('http')

let h = request => {
	let allH = ''

	for (key in request.headers)
		allH += `<h3>` + key + ` : ` + request.headers[key] + `</h3>`

	return allH
}

http
	.createServer(function (request, response) {
		let body = ''
		request.on('data', data => (body += data))

		response.writeHead(200, { 'Content-Type': 'text/html' })

		request.on('end', () =>
			response.end(
				`<!DOCTYPE html>` +
					`<html lang="en">` +
					`<head>` +
					`<meta charset="UTF-8">` +
					`<meta name="viewport" content="width=device-width, initial-scale=1.0">` +
					`<title>Лаб02</title>` +
					`</head>` +
					`<body>` +
					`<h1>Структура запроса:</h1>` +
					`<h2> Метод : ` +
					request.method +
					'</h2>' +
					`<h2> Uri : ` +
					request.url +
					'</h2>' +
					`<h2> Версия : ` +
					request.httpVersion +
					'</h2>' +
					`<h2> Заголовки : </h2>` +
					h(request) +
					`<br><br>` +
					`<h1> Тело запроса : ` +
					body +
					`</h1>` +
					`</body>` +
					`</html>`,
			),
		)
	})
	.listen(3000)

console.log('http://localhost:3000/')
