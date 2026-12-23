const WebSocket = require('ws')
const fs = require('fs')
const path = require('path')

const PORT = 4000
const DOWNLOAD_DIR = path.join(__dirname, 'download')

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WS-сервер запущен на порту ${PORT}`)
})

wss.on('connection', (ws, req) => {
	console.log(`[SERVER] Клиент подключён: ${req.socket.remoteAddress}`)

	ws.on('message', (message, isBinary) => {
		try {
			if (isBinary) {
				ws.send(
					JSON.stringify({
						type: 'error',
						message: 'Сервер ожидает текстовый JSON-запрос',
					}),
				)
				return
			}

			const text = message.toString()
			const data = JSON.parse(text)

			if (data.type !== 'get-file') {
				ws.send(
					JSON.stringify({
						type: 'error',
						message: 'Неизвестный тип запроса',
					}),
				)
				return
			}

			const requestedFile = path.basename(data.fileName)
			const filePath = path.join(DOWNLOAD_DIR, requestedFile)

			if (!fs.existsSync(filePath)) {
				ws.send(
					JSON.stringify({
						type: 'error',
						message: `Файл ${requestedFile} не найден`,
					}),
				)
				return
			}

			const fileBuffer = fs.readFileSync(filePath)
			const stats = fs.statSync(filePath)

			console.log(`[SERVER] Отправка файла: ${requestedFile}`)

			ws.send(
				JSON.stringify({
					type: 'file-meta',
					fileName: requestedFile,
					fileSize: stats.size,
				}),
			)

			ws.send(fileBuffer)

			console.log(`[SERVER] Файл ${requestedFile} отправлен`)
		} catch (err) {
			console.error('[SERVER] Ошибка:', err.message)
			ws.send(
				JSON.stringify({
					type: 'error',
					message: err.message,
				}),
			)
		}
	})

	ws.on('close', () => {
		console.log('[SERVER] Клиент отключён')
	})

	ws.on('error', err => {
		console.error('[SERVER] Ошибка сокета:', err.message)
	})
})
