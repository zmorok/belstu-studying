var http = require('http')
var url = require('url')
var DB = require('./DB')

var db = new DB.DB()

db.on('GET', (req, res) => {
	console.log('EMMITING GET:\n\t')
	res.end(JSON.stringify(db.select()))
})

db.on('POST', (req, res) => {
	console.log('EMMITING POST:\n\t')

	let r = ''
	req.on('data', data => {
		r += data
	})
	req.on('end', () => {
		let row = JSON.parse(r)
		db.insert(row)
		res.end(JSON.stringify(row))
	})
})

db.on('PUT', (req, res) => {
	console.log('EMMITING PUT:\n\t')
	let r = ''
	req.on('data', data => {
		r += data
	})
	req.on('end', () => {
		let row = JSON.parse(r)
		db.update(row)
		res.end(JSON.stringify(row))
	})
})

db.on('DELETE', (req, res) => {
	console.log('EMMITING DELETE:\n\t')

	let id = parseInt(url.parse(req.url, true).query.id)
	const r = db.delete(id)
	res.end(JSON.stringify(r))
})

http
	.createServer((req, res) => {
		if (url.parse(req.url).pathname === '/api/db') {
			res.writeHead(200, { 'content-type': 'application/json; charset=utf-8' })
			db.emit(req.method, req, res)
		} else {
			console.log('TRY /api/db')
		}
	})
	.listen(5000, () => {
		console.log('http://localhost:5000')
	})
