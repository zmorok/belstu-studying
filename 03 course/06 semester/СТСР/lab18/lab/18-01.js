const http = require('http')
const { sequelize, entities } = require('./18-01m')
const fs = require('fs')
const path = require('path')
const { URL } = require('url')

const PORT = 3000

// send functions
function sendJson(res, statusCode, data) {
	const body = JSON.stringify(data, null, 2)

	res.writeHead(statusCode, {
		'Content-Type': 'application/json; charset=utf-8',
		'Content-Length': Buffer.byteLength(body),
	})

	res.end(body)
}

function sendHtml(res, html) {
	res.writeHead(200, {
		'Content-Type': 'text/html; charset=utf-8',
		'Content-Length': Buffer.byteLength(html),
	})

	res.end(html)
}

function sendError(res, statusCode, message, details = null) {
	sendJson(res, statusCode, { error: message, details })
}

// handler for request body
function readRequestBody(req) {
	return new Promise((resolve, reject) => {
		let body = ''

		req.on('data', chunk => {
			body += chunk

			if (body.length > 1000000) {
				reject(new Error('Request body is too large'))
				req.destroy()
			}
		})

		req.on('end', () => {
			if (!body.trim()) {
				resolve({})
				return
			}

			try {
				resolve(JSON.parse(body))
			} catch {
				reject(new Error('Invalid JSON body'))
			}
		})

		req.on('error', reject)
	})
}

function validateRequiredFields(entity, data, includeKey = true) {
	const missing = []

	for (const field of entity.fields) {
		if (!includeKey && field === entity.key) continue

		if (
			data[field] === undefined ||
			data[field] === null ||
			data[field] === ''
		) {
			missing.push(field)
		}
	}

	return missing
}

function pickFields(entity, data) {
	const result = {}

	for (const field of entity.fields) {
		result[field] = data[field]
	}

	return result
}

// select from table
async function getAll(entityName) {
	const entity = entities[entityName]

	const records = await entity.model.findAll({
		raw: true,
	})

	return records
}

// insert into table
async function insertEntity(entityName, data) {
	const entity = entities[entityName]

	const missing = validateRequiredFields(entity, data, true)
	if (missing.length > 0) {
		const error = new Error(`Missing required fields: ${missing.join(', ')}`)
		error.statusCode = 400
		throw error
	}

	const inserted = await entity.model.create(pickFields(entity, data))

	return inserted.toJSON()
}

// update table
async function updateEntity(entityName, data) {
	const entity = entities[entityName]

	if (!data[entity.key]) {
		const error = new Error(`Missing key field: ${entity.key}`)
		error.statusCode = 400
		throw error
	}

	const missing = validateRequiredFields(entity, data, true)
	if (missing.length > 0) {
		const error = new Error(`Missing required fields: ${missing.join(', ')}`)
		error.statusCode = 400
		throw error
	}

	const record = await entity.model.findByPk(data[entity.key])

	if (!record) {
		const error = new Error(
			`${entity.model.getTableName()} record was not found`,
		)
		error.statusCode = 404
		throw error
	}

	for (const field of entity.fields) {
		if (field !== entity.key) {
			record[field] = data[field]
		}
	}

	await record.save()

	return record.toJSON()
}

// delete from table
async function deleteEntity(entityName, id) {
	const entity = entities[entityName]

	const record = await entity.model.findByPk(id)

	if (!record) {
		const error = new Error(
			`${entity.model.getTableName()} record was not found`,
		)
		error.statusCode = 404
		throw error
	}

	const deleted = record.toJSON()

	await record.destroy()

	return deleted
}

function getIndexHtml() {
	return fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8')
}

async function handleApiRequest(req, res, pathname) {
	const parts = pathname.split('/').filter(Boolean)

	if (parts[0] !== 'api') {
		return false
	}

	const entityName = parts[1]
	const id = parts[2]

	if (!entities[entityName]) {
		sendError(res, 404, 'Unknown API route')
		return true
	}

	try {
		if (req.method === 'GET' && !id) {
			const data = await getAll(entityName)
			sendJson(res, 200, data)
			return true
		}

		if (req.method === 'POST' && !id) {
			const body = await readRequestBody(req)
			const inserted = await insertEntity(entityName, body)
			sendJson(res, 201, inserted)
			return true
		}

		if (req.method === 'PUT' && !id) {
			const body = await readRequestBody(req)
			const updated = await updateEntity(entityName, body)
			sendJson(res, 200, updated)
			return true
		}

		if (req.method === 'DELETE' && id) {
			const deleted = await deleteEntity(entityName, id)
			sendJson(res, 200, deleted)
			return true
		}

		sendError(res, 405, 'Method is not allowed for this route')
		return true
	} catch (error) {
		sendError(
			res,
			error.statusCode || 500,
			error.message || 'Server error',
			error.parent?.message || error.original?.message || error.message,
		)

		return true
	}
}

const server = http.createServer(async (req, res) => {
	const url = new URL(req.url, `http://${req.headers.host}`)
	const pathname = url.pathname

	if (req.method === 'GET' && pathname === '/') {
		sendHtml(res, getIndexHtml())
		return
	}

	const handled = await handleApiRequest(req, res, pathname)

	if (!handled) {
		sendError(res, 404, 'Route was not found')
	}
})

async function start() {
	try {
		await sequelize.authenticate()
		console.log('Connected to SQL Server database DSZ through Sequelize')

		server.listen(PORT, () => {
			console.log(`HTTP-Server 14-01.js started on http://localhost:${PORT}`)
		})
	} catch (error) {
		console.error('Database connection failed:', error)
		process.exit(1)
	}
}

start()
