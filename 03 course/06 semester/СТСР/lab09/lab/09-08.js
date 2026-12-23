import http from 'http'
import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

const fileName = 'demo.mp4'
const savePath = path.join(__dirname, 'downloaded_' + fileName)

const options = {
	hostname: 'localhost',
	port: 3000,
	path: `/files/${fileName}`,
	method: 'GET',
}

const req = http.request(options, res => {
	console.log(`Status code: ${res.statusCode}`)

	if (res.statusCode !== 200) {
		let errorText = ''

		res.on('data', chunk => {
			errorText += chunk.toString('utf-8')
		})

		res.on('end', () => {
			console.log('Ошибка загрузки файла')
			console.log(errorText)
		})

		return
	}

	const fileStream = fs.createWriteStream(savePath)

	res.pipe(fileStream)

	fileStream.on('finish', () => {
		fileStream.close()
		console.log(`Файл сохранён: ${savePath}`)
	})

	fileStream.on('error', err => {
		console.error('Ошибка записи файла:', err.message)
	})
})

req.on('error', err => {
	console.error('Request error:', err.message)
})

req.end()
