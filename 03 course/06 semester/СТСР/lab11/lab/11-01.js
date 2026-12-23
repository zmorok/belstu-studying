const WebSocket = require('ws')
const fs = require('fs')
const path = require('path')

const PORT = 4000
const UPLOAD_DIR = path.join(__dirname, 'upload')

const wss = new WebSocket.Server({ port: PORT }, () => {
	console.log(`[SERVER] WS-сервер запущен на порту ${PORT}`)
})

wss.on('connection', (ws, req) => {
	console.log(`[SERVER] Клиент подключён: ${req.socket.remoteAddress}`)

	let fileInfo = null

	ws.on('message', (message, isBinary) => {
		try {
			// ожидаем JSON с метаданными файла
			if (!isBinary) {
				const text = message.toString()
				const data = JSON.parse(text)

				if (data.type === 'file-meta') {
					fileInfo = {
						fileName: path.basename(data.fileName),
						fileSize: data.fileSize || 0,
					}

					console.log(
						`[SERVER] Получены метаданные: ${fileInfo.fileName}, ${fileInfo.fileSize} байт`,
					)

					ws.send(
						JSON.stringify({
							type: 'ready',
							message: `Готов принять файл ${fileInfo.fileName}`,
						}),
					)
				} else {
					ws.send(
						JSON.stringify({
							type: 'error',
							message: 'Неизвестный тип текстового сообщения',
						}),
					)
				}
				// ожидаем бинарные данные файла
			} else {
				if (!fileInfo) {
					ws.send(
						JSON.stringify({
							type: 'error',
							message: 'Сначала нужно отправить метаданные файла',
						}),
					)
					return
				}

				const savePath = path.join(UPLOAD_DIR, fileInfo.fileName)
				fs.writeFileSync(savePath, message)

				console.log(`[SERVER] Файл сохранён: ${savePath}`)

				ws.send(
					JSON.stringify({
						type: 'success',
						message: `Файл ${fileInfo.fileName} успешно загружен`,
						savedAs: savePath,
					}),
				)

				fileInfo = null
			}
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
