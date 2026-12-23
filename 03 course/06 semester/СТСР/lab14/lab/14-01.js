const http = require('http')
const sql = require('mssql')
const fs = require('fs')
const path = require('path')
const { URL } = require('url')

const PORT = 3000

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

const poolPromise = new sql.ConnectionPool(dbConfig)
	.connect()
	.then(pool => {
		console.log('Connected to SQL Server database DSZ')
		return pool
	})
	.catch(err => {
		console.error('Database connection failed:', err)
		process.exit(1)
	})

const entities = {
	faculties: {
		table: 'FACULTY',
		key: 'FACULTY',
		fields: ['FACULTY', 'FACULTY_NAME'],
	},

	pulpits: {
		table: 'PULPIT',
		key: 'PULPIT',
		fields: ['PULPIT', 'PULPIT_NAME', 'FACULTY'],
	},

	subjects: {
		table: 'SUBJECT',
		key: 'SUBJECT',
		fields: ['SUBJECT', 'SUBJECT_NAME', 'PULPIT'],
	},

	auditoriumstypes: {
		table: 'AUDITORIUM_TYPE',
		key: 'AUDITORIUM_TYPE',
		fields: ['AUDITORIUM_TYPE', 'AUDITORIUM_TYPENAME'],
	},

	auditoriums: {
		table: 'AUDITORIUM',
		key: 'AUDITORIUM',
		fields: [
			'AUDITORIUM',
			'AUDITORIUM_NAME',
			'AUDITORIUM_CAPACITY',
			'AUDITORIUM_TYPE',
		],
	},
}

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
	sendJson(res, statusCode, {
		error: message,
		details,
	})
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

function addInputs(request, entity, data, includeKey = true) {
	for (const field of entity.fields) {
		if (!includeKey && field === entity.key) continue

		request.input(field, data[field])
	}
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

// select from table
async function getAll(entityName) {
	const entity = entities[entityName]

	const pool = await poolPromise
	const result = await pool.request().query(`SELECT * FROM ${entity.table}`)

	return result.recordset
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

	const pool = await poolPromise
	const request = pool.request()

	addInputs(request, entity, data, true)

	const columns = entity.fields.join(', ')
	const values = entity.fields.map(field => `@${field}`).join(', ')

	const result = await request.query(`
		INSERT INTO ${entity.table} (${columns})
		OUTPUT inserted.*
		VALUES (${values})
	`)

	return result.recordset[0]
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

	const pool = await poolPromise
	const request = pool.request()

	addInputs(request, entity, data, true)

	const setClause = entity.fields
		.filter(field => field !== entity.key)
		.map(field => `${field} = @${field}`)
		.join(', ')

	const result = await request.query(`
		UPDATE ${entity.table}
		SET ${setClause}
		OUTPUT inserted.*
		WHERE ${entity.key} = @${entity.key}
	`)

	if (result.recordset.length === 0) {
		const error = new Error(`${entity.table} record was not found`)
		error.statusCode = 404
		throw error
	}

	return result.recordset[0]
}

// delete from table
async function deleteEntity(entityName, id) {
	const entity = entities[entityName]
	const pool = await poolPromise

	const result = await pool.request().input('id', id).query(`
			DELETE FROM ${entity.table}
			OUTPUT deleted.*
			WHERE ${entity.key} = @id
		`)

	if (result.recordset.length === 0) {
		const error = new Error(`${entity.table} record was not found`)
		error.statusCode = 404
		throw error
	}

	return result.recordset[0]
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
			error.originalError?.info?.message || error.message,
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

server.listen(PORT, () => {
	console.log(`HTTP-Server 14-01.js started on http://localhost:${PORT}`)
})
