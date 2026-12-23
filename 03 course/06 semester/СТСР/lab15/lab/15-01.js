const http = require('http')
const { MongoClient } = require('mongodb')

const PORT = 3000
const CONNECTION_STRING = 'mongodb://user:password@localhost:27017/'
const DB_NAME = 'BSTU'

const sendJson = (res, statusCode, data) => {
	res.writeHead(statusCode, { 'Content-Type': 'application/json' })
	res.end(JSON.stringify(data))
}

const sendError = (res, statusCode, message) => {
	sendJson(res, statusCode, { error: message })
}

const getRequestBody = req => {
	return new Promise((resolve, reject) => {
		let body = ''
		req.on('data', chunk => {
			body += chunk.toString()
		})
		req.on('end', () => {
			try {
				if (body === '') resolve({})
				else resolve(JSON.parse(body))
			} catch (error) {
				reject(new Error('Неверный формат JSON'))
			}
		})
	})
}

const client = new MongoClient(CONNECTION_STRING)

async function startServer() {
	try {
		await client.connect()
		console.log('Успешное подключение к MongoDB')

		const db = client.db(DB_NAME)
		const faculties = db.collection('faculty')
		const pulpits = db.collection('pulpit')

		const server = http.createServer(async (req, res) => {
			const urlParts = req.url.split('?')[0].split('/').filter(Boolean)

			try {
				if (urlParts[0] === 'api') {
					const resource = urlParts[1]
					const id = urlParts[2]

					const isFaculties = resource === 'faculties'
					const isPulpits = resource === 'pulpits'

					if (!isFaculties && !isPulpits)
						return sendError(res, 404, 'Неверный маршрут API')

					const collection = isFaculties ? faculties : pulpits
					const idFieldName = isFaculties ? 'faculty' : 'pulpit'

					if (req.method === 'GET' && !id) {
						const data = await collection.find({}).toArray()
						return sendJson(res, 200, data)
					}

					if (req.method === 'POST' && !id) {
						const body = await getRequestBody(req)
						await collection.insertOne(body)
						return sendJson(res, 201, body)
					}

					if (req.method === 'PUT' && !id) {
						const body = await getRequestBody(req)
						const codeToUpdate = body[idFieldName]

						if (!codeToUpdate) {
							return sendError(res, 400, `Нет поля ${idFieldName} в теле`)
						}

						const updatedDoc = await collection.findOneAndUpdate(
							{ [idFieldName]: codeToUpdate },
							{ $set: body },
							{ returnDocument: 'after', projection: { _id: 0 } },
						)

						if (!updatedDoc) {
							return sendError(res, 404, 'Запись для обновления не найдена')
						}
						return sendJson(res, 200, updatedDoc)
					}

					if (req.method === 'DELETE' && id) {
						const deletedDoc = await collection.findOneAndDelete(
							{ [idFieldName]: id },
							{ projection: { _id: 0 } },
						)

						if (!deletedDoc) {
							return sendError(res, 404, 'Запись для удаления не найдена')
						}
						return sendJson(res, 200, deletedDoc)
					}
				}

				sendError(res, 404, 'Route was not found')
			} catch (err) {
				sendError(res, 400, err.message)
			}
		})

		server.listen(PORT, () => {
			console.log(`Сервер запущен на http://localhost:${PORT}`)
		})
	} catch (err) {
		console.error('Ошибка при запуске сервера:', err.message)
		process.exit(1)
	}
}

startServer()
