import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

const filesHandler = (req, res) => {
	const parsedUrl = new URL(req.url, 'http://localhost:3000')
	const parts = parsedUrl.pathname.split('/').filter(Boolean)

	const staticPath = path.join(__dirname, 'static')

	// GET /files
	if (req.method === 'GET' && parts.length === 1 && parts[0] === 'files') {
		fs.readdir(staticPath, (err, files) => {
			if (err) {
				res.writeHead(500, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end('<h1>Ошибка чтения директории static</h1>')
				return
			}

			res.setHeader('X-static-files-count', files.length)
			res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`<h1>Количество файлов в static: ${files.length}</h1>`)
		})

		return true
	}

	// GET /files/filename
	if (req.method === 'GET' && parts.length === 2 && parts[0] === 'files') {
		const filename = parts[1]
		const filePath = path.join(staticPath, filename)

		// защита от кривых путей
		if (!filePath.startsWith(staticPath)) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end('<h1>Некорректный путь к файлу</h1>')
			return true
		}

		fs.access(filePath, fs.constants.F_OK, err => {
			if (err) {
				res.writeHead(404, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end('<h1>Файл не найден</h1>')
				return
			}

			const stream = fs.createReadStream(filePath)

			stream.on('error', () => {
				res.writeHead(500, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end('<h1>Ошибка чтения файла</h1>')
			})

			res.writeHead(200)
			stream.pipe(res)
		})

		return true
	}

	return false
}

export default filesHandler
