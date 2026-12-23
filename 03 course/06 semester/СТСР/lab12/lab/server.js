const http = require('http')
const fs = require('fs')
const path = require('path')
const url = require('url')

const PORT = 5000
const ROOT = __dirname
const STUDENTS_FILE = path.join(ROOT, 'StudentList.json')
const BACKUP_DIR = path.join(ROOT, 'backups')

const clients = new Set()

function sendJson(res, statusCode, payload) {
	const body = JSON.stringify(payload, null, 2)

	res.writeHead(statusCode, {
		'Content-Type': 'application/json; charset=utf-8',
		'Content-Length': Buffer.byteLength(body),
	})

	res.end(body)
}

function sendError(res, statusCode, message) {
	sendJson(res, statusCode, { error: statusCode, message })
}

function readStudents() {
	const text = fs.readFileSync(STUDENTS_FILE, 'utf8')
	const data = JSON.parse(text || '[]')

	if (!Array.isArray(data)) {
		throw new Error('StudentList.json должен содержать массив')
	}

	return data
}

function writeStudents(students) {
	fs.writeFileSync(STUDENTS_FILE, JSON.stringify(students, null, 2), 'utf8')
}

function readRequestBody(req) {
	return new Promise((resolve, reject) => {
		let body = ''

		req.on('data', chunk => {
			body += chunk

			if (body.length > 1000000) {
				req.destroy()
				reject(new Error('Слишком большой запрос'))
			}
		})

		req.on('end', () => resolve(body))
		req.on('error', reject)
	})
}

async function readJsonBody(req) {
	const body = await readRequestBody(req)

	if (!body.trim()) {
		throw new Error('Тело запроса пустое')
	}

	return JSON.parse(body)
}

function validateStudent(student) {
	if (!student || typeof student !== 'object' || Array.isArray(student)) {
		return 'Студент должен быть JSON-объектом'
	}

	if (!Number.isInteger(student.id) || student.id <= 0) {
		return 'Поле id должно быть положительным целым числом'
	}

	if (!student.name || typeof student.name !== 'string') {
		return 'Поле name обязательно и должно быть строкой'
	}

	return null
}

function sleep(ms) {
	return new Promise(_ => setTimeout(_, ms))
}

function pad2(n) {
	return String(n).padStart(2, '0')
}

function timestamp() {
	const d = new Date()

	return (
		`${d.getFullYear()}` +
		`${pad2(d.getMonth() + 1)}` +
		`${pad2(d.getDate())}` +
		`${pad2(d.getHours())}` +
		`${pad2(d.getMinutes())}` +
		`${pad2(d.getSeconds())}`
	)
}

function backupDateFromName(filename) {
	const match = /^(\d{8})\d{6}_StudentList\.json$/.exec(filename)
	return match ? match[1] : null
}

function listBackups() {
	return fs
		.readdirSync(BACKUP_DIR, { withFileTypes: true })
		.filter(
			file => file.isFile() && /^\d{14}_StudentList\.json$/.test(file.name),
		)
		.map(file => file.name)
		.sort()
}

function notifyBackupChanged(event, filename) {
	const payload = JSON.stringify({
		event,
		filename,
		time: new Date().toISOString(),
	})

	for (const res of clients) {
		res.write('event: backup-change\n')
		res.write(`data: ${payload}\n\n`)
	}
}

function subscribe(req, res) {
	res.writeHead(200, {
		'Content-Type': 'text/event-stream; charset=utf-8',
		'Cache-Control': 'no-cache',
		Connection: 'keep-alive',
		'Access-Control-Allow-Origin': '*',
	})

	res.write('event: connected\n')
	res.write(
		`data: ${JSON.stringify({
			message: 'Клиент подписан на изменения backup-файлов',
		})}\n\n`,
	)

	clients.add(res)

	req.on('close', () => {
		clients.delete(res)
	})
}

fs.watch(BACKUP_DIR, { persistent: false }, (eventType, filename) => {
	if (filename && filename.endsWith('_StudentList.json')) {
		notifyBackupChanged(eventType, filename)
	}
})

async function handleStudents(req, res, pathname) {
	const idMatch = /^\/(\d+)$/.exec(pathname)

	if (req.method === 'GET' && pathname === '/') {
		sendJson(res, 200, readStudents())
		return true
	}

	if (req.method === 'GET' && idMatch) {
		const id = Number(idMatch[1])
		const student = readStudents().find(item => item.id === id)

		if (!student) {
			sendError(res, 404, `Студент с id=${id} не найден`)
			return true
		}

		sendJson(res, 200, student)
		return true
	}

	if (req.method === 'POST' && pathname === '/') {
		const student = await readJsonBody(req)
		const validationError = validateStudent(student)

		if (validationError) {
			sendError(res, 400, validationError)
			return true
		}

		const students = readStudents()

		if (students.some(item => item.id === student.id)) {
			sendError(res, 409, `Студент с id=${student.id} уже существует`)
			return true
		}

		students.push(student)
		writeStudents(students)

		sendJson(res, 201, student)
		return true
	}

	if (req.method === 'PUT' && pathname === '/') {
		const student = await readJsonBody(req)
		const validationError = validateStudent(student)

		if (validationError) {
			sendError(res, 400, validationError)
			return true
		}

		const students = readStudents()
		const index = students.findIndex(item => item.id === student.id)

		if (index === -1) {
			sendError(res, 404, `Студент с id=${student.id} не найден`)
			return true
		}

		students[index] = student
		writeStudents(students)

		sendJson(res, 200, student)
		return true
	}

	if (req.method === 'DELETE' && idMatch) {
		const id = Number(idMatch[1])
		const students = readStudents()
		const index = students.findIndex(item => item.id === id)

		if (index === -1) {
			sendError(res, 404, `Студент с id=${id} не найден`)
			return true
		}

		const deleted = students.splice(index, 1)[0]
		writeStudents(students)

		sendJson(res, 200, deleted)
		return true
	}

	return false
}

async function handleBackups(req, res, pathname) {
	if (req.method === 'GET' && pathname === '/backup') {
		sendJson(res, 200, listBackups())
		return true
	}

	if (req.method === 'POST' && pathname === '/backup') {
		await sleep(2000)

		const filename = `${timestamp()}_StudentList.json`
		const destination = path.join(BACKUP_DIR, filename)

		fs.copyFileSync(STUDENTS_FILE, destination)

		sendJson(res, 201, {
			message: 'Копия создана',
			filename,
		})

		return true
	}

	const deleteMatch = /^\/backup\/(\d{8})$/.exec(pathname)

	if (req.method === 'DELETE' && deleteMatch) {
		const borderDate = deleteMatch[1]
		const files = listBackups()
		const deleted = []

		for (const file of files) {
			const fileDate = backupDateFromName(file)

			if (fileDate && fileDate > borderDate) {
				fs.unlinkSync(path.join(BACKUP_DIR, file))
				deleted.push(file)
			}
		}

		sendJson(res, 200, {
			message: 'Удаление старых копий выполнено',
			deleted,
		})

		return true
	}

	return false
}

const server = http.createServer(async (req, res) => {
	const { pathname } = url.parse(req.url, true)

	try {
		if (req.method === 'GET' && pathname === '/subscribe') {
			subscribe(req, res)
			return
		}

		if (await handleBackups(req, res, pathname)) return
		if (await handleStudents(req, res, pathname)) return

		sendError(res, 404, 'Маршрут не найден')
	} catch (error) {
		if (error instanceof SyntaxError) {
			sendError(res, 400, 'Некорректный JSON')
			return
		}

		sendError(res, 500, error.message || 'Внутренняя ошибка сервера')
	}
})

server.listen(PORT, () => {
	console.log(`Server started: http://localhost:${PORT}`)
})
