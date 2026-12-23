import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

const uploadHandler = (req, res) => {
	const parsedUrl = new URL(req.url, 'http://localhost:3000')
	const pathname = parsedUrl.pathname

	const staticPath = path.join(__dirname, 'static')

	if (!fs.existsSync(staticPath)) {
		fs.mkdirSync(staticPath, { recursive: true })
	}

	if (req.method === 'GET' && pathname === '/upload') {
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<!DOCTYPE html>
			<html lang="ru">
			<head>
				<meta charset="UTF-8">
				<title>Upload</title>
			</head>
			<body>
				<h1>/upload</h1>
				<form action="/upload" method="POST" enctype="multipart/form-data">
					<input type="file" name="file" required>
					<button type="submit">Загрузить</button>
				</form>
			</body>
			</html>
		`)
		return true
	}

	if (req.method === 'POST' && pathname === '/upload') {
		const contentType = req.headers['content-type'] || ''
		const boundaryMatch = contentType.match(/boundary=(.+)$/)

		if (!boundaryMatch) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end('<h1>Ошибка: boundary не найден</h1>')
			return true
		}

		let result = ''

		req.on('data', chunk => {
			result += chunk.toString('binary')
		})

		req.on('end', () => {
			try {
				const filenameMatch = result.match(/filename="([^"]*)"/)
				if (!filenameMatch || !filenameMatch[1]) {
					res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
					res.end('<h1>Ошибка: файл не найден в запросе</h1>')
					return
				}

				const filename = path.basename(filenameMatch[1])
				const boundary = '--' + boundaryMatch[1]
				const multipartParts = result.split(boundary)

				let fileSaved = false

				for (const part of multipartParts) {
					if (!part.includes('filename=')) continue

					const start = part.indexOf('\r\n\r\n')
					if (start === -1) continue

					let fileContent = part.slice(start + 4)

					if (fileContent.endsWith('\r\n')) {
						fileContent = fileContent.slice(0, -2)
					}

					const buffer = Buffer.from(fileContent, 'binary')
					fs.writeFileSync(path.join(staticPath, filename), buffer)
					fileSaved = true
					break
				}

				if (!fileSaved) {
					res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
					res.end('<h1>Ошибка: не удалось извлечь содержимое файла</h1>')
					return
				}

				res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end(`
					<h1>Файл загружен</h1>
					<p>Имя файла: ${filename}</p>
				`)
			} catch {
				res.writeHead(500, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end('<h1>Ошибка при обработке загруженного файла</h1>')
			}
		})

		return true
	}

	return false
}

export default uploadHandler
