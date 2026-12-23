const WebSocket = require('ws')
const fs = require('fs')
const path = require('path')

const SERVER_URL = 'ws://localhost:4000'
const SAVE_DIR = path.join(__dirname, 'test11-02c')
const REQUESTED_FILE = 'downpng.png'

const ws = new WebSocket(SERVER_URL)

let currentFileInfo = null

ws.on('open', () => {
	console.log('[CLIENT] Подключение к серверу установлено')

	ws.send(
		JSON.stringify({
			type: 'get-file',
			fileName: REQUESTED_FILE,
		}),
	)

	console.log(`[CLIENT] Запрошен файл: ${REQUESTED_FILE}`)
})

ws.on('message', (message, isBinary) => {
	try {
		if (!isBinary) {
			const response = JSON.parse(message.toString())
			console.log('[CLIENT] Ответ сервера:', response)

			if (response.type === 'file-meta') {
				currentFileInfo = response
			}

			if (response.type === 'error') {
				ws.close()
			}

			return
		}

		if (!currentFileInfo) {
			console.error('[CLIENT] Получены бинарные данные без метаданных')
			ws.close()
			return
		}

		const savePath = path.join(SAVE_DIR, currentFileInfo.fileName)
		fs.writeFileSync(savePath, message)

		console.log(`[CLIENT] Файл сохранён: ${savePath}`)
		ws.close()
	} catch (err) {
		console.error('[CLIENT] Ошибка:', err.message)
		ws.close()
	}
})

ws.on('close', () => {
	console.log('[CLIENT] Соединение закрыто')
})

ws.on('error', err => {
	console.error('[CLIENT] Ошибка сокета:', err.message)
})
