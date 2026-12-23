const WebSocket = require('ws')
const fs = require('fs')
const path = require('path')

const SERVER_URL = 'ws://localhost:4000'

// файл для отправки
const filePath = path.join(__dirname, 'test11-01c', 'photo.png')

if (!fs.existsSync(filePath)) {
	console.error(`[CLIENT] Файл не найден: ${filePath}`)
	process.exit(1)
}

const fileBuffer = fs.readFileSync(filePath)
const fileName = path.basename(filePath)

const ws = new WebSocket(SERVER_URL)

ws.on('open', () => {
	console.log('[CLIENT] Подключение к серверу установлено')

	// отправка метаданных
	const meta = {
		type: 'file-meta',
		fileName: fileName,
		fileSize: fileBuffer.length,
	}

	ws.send(JSON.stringify(meta))
	console.log('[CLIENT] Метаданные файла отправлены')
})

ws.on('message', message => {
	const response = JSON.parse(message.toString())
	console.log('[CLIENT] Ответ сервера:', response)

	// после подтверждения отправка бинарных данных файла
	if (response.type === 'ready') {
		ws.send(fileBuffer)
		console.log('[CLIENT] Бинарные данные файла отправлены')
	}

	if (response.type === 'success' || response.type === 'error') {
		ws.close()
	}
})

ws.on('close', () => {
	console.log('[CLIENT] Соединение закрыто')
})

ws.on('error', err => {
	console.error('[CLIENT] Ошибка:', err.message)
})
