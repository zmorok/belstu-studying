const http = require('http')

const connectionHandler = require('./connection').default
const headersHandler = require('./headers').default
const parameterHandler = require('./parameter').default
const closeHandler = require('./close').default
const socketHandler = require('./socket').default
const reqDataHandler = require('./req-data').default
const respStatusHandler = require('./resp-status').default
const formParameterHandler = require('./formparameter').default
const jsonHandler = require('./json').default
const xmlHandler = require('./xml').default
const filesHandler = require('./files').default
const uploadHandler = require('./upload').default
const postHandler = require('./post').default

const PORT = 3000
const HOST = `http://localhost:${PORT}`

const connections = []

const serverHandler = async (req, res) => {
	if (connectionHandler(req, res, server)) return
	if (headersHandler(req, res)) return
	if (parameterHandler(req, res)) return
	if (closeHandler(req, res, server)) return
	if (socketHandler(req, res)) return
	if (reqDataHandler(req, res)) return
	if (respStatusHandler(req, res)) return
	if (formParameterHandler(req, res)) return
	if (jsonHandler(req, res)) return
	if (xmlHandler(req, res)) return
	if (filesHandler(req, res)) return
	if (uploadHandler(req, res)) return

	if (postHandler(req, res)) return

	res.writeHead(404, { 'Content-Type': 'text/html; charset=utf-8' })
	res.end('<h1>404 Not Found</h1>')
}

const server = http.createServer(serverHandler)

server.on('connection', socket => {
	const item = {
		id: connections.length + 1,
		address: socket.remoteAddress,
		port: socket.remotePort,
	}

	connections.push(item)

	console.log(`Новое соединение #${item.id}: ${item.address}:${item.port}`)

	socket.on('close', () => {
		console.log(`Соединение закрыто: ${item.address}:${item.port}`)
	})
})

server.listen(PORT, () => {
	console.log(`Start HTTP-server at ${HOST}`)
})
