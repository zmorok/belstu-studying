const http = require('http')
const url = require('url')
const fs = require('fs')

const fact = k => {
	return k < 2 ? 1 : k * fact(k - 1)
}

const factAsync = (k, cb) => {
	process.nextTick(() => cb(null, fact(k)))
}

const server = http.createServer((req, res) => {
	if (req.method == 'GET' && url.parse(req.url).pathname == '/fact') {
		let k = parseInt(url.parse(req.url, true).query.k)

		res.writeHead('200', { 'content-type': 'application/json; charset=utf-8' })
		factAsync(k, (e, r) => res.end(JSON.stringify({ k: k, fact: r })))
	} else if (req.method == 'GET' && url.parse(req.url).pathname == '/') {
		res.writeHead('200', { 'content-type': 'text/html; charset=utf-8' })
		res.end(fs.readFileSync('./03-03.html'))
	}
})

server.listen(5000, () => {
	console.log('http://localhost:5000')
})
