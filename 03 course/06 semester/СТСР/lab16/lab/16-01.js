const http = require('http')
const fs = require('fs')
const path = require('path')
const { graphql } = require('graphql')

const schema = require('./graphql/schema')
const rootValue = require('./graphql/resolvers')
const { getPool, closePool } = require('./db/pool')

const port = 3001

const dbConfig = {
	user: 'student',
	password: 'Pa$$w0rd',
	server: '80.94.224.209',
	database: 'DSZ',
	options: {
		encrypt: false,
		trustServerCertificate: true,
	},
}

function sendJson(res, data) {
	res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' })
	res.end(JSON.stringify(data))
}

function sendError(res, statusCode, message, details = null) {
	sendJson(res, statusCode, { error: message, details })
}

function readBody(req) {
	return new Promise((resolve, reject) => {
		let body = ''
		req.on('data', chunk => (body += chunk))
		req.on('end', () => {
			try {
				resolve(body)
			} catch {
				reject(new Error('Invalid JSON body'))
			}
		})
	})
}

function sendGraphiql(res) {
	const html = fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8')
	res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
	res.end(html)
}

async function graphqlHandler(req, res) {
	if (req.method === 'GET') return sendGraphiql(res)

	if (req.method === 'POST') {
		const body = await readBody(req)
		const data = JSON.parse(body)

		const result = await graphql({
			schema: schema,
			source: data.query,
			rootValue: rootValue,
		})

		return sendJson(res, result)
	}

	sendError(res, 405, 'Method Not Allowed')
}

const server = http.createServer((req, res) => {
	if (req.url === '/') {
		res.writeHead(302, {
			Location: '/graphql',
		})

		return res.end()
	}

	if (req.url === '/graphql') {
		return graphqlHandler(req, res)
	}

	sendError(res, 404, 'Not Found')
})

async function start() {
	try {
		await getPool(dbConfig)

		server.listen(port, () => {
			console.log(`GraphQL started: http://localhost:${port}/graphql`)
		})
	} catch (error) {
		console.log("Can't connect to MSSQL:", error.message)
	}
}

async function shutdown() {
	await closePool()
	server.close(() => process.exit(0))
}

process.on('SIGINT', shutdown)

start()
