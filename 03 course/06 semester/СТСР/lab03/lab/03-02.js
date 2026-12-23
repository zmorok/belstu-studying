const http = require('http')
const url = require('url')

let fact = k => {
	return k < 2 ? k : k * fact(k - 1)
}

const server = http.createServer((req, res) => {
	if (req.method == 'GET' && url.parse(req.url).pathname == '/fact') {
		let k = parseInt(url.parse(req.url, true).query.k)

		if (Number.isInteger(k)) {
			console.log('NUM: ' + k)
			res.writeHead('200', {
				'content-type': 'application/json; charset=utf-8',
			})
			res.end(JSON.stringify({ k: k, fact: fact(k) }))
		} else {
			console.log('NOT NUM:' + k)
		}

		console.log(req.url)
	}
})

server.listen(5000, () => {
	console.log('http://localhost:5000')
})
