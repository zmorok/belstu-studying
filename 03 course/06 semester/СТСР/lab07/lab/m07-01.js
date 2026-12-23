const fs = require('fs').promises
const path = require('path')

const mimeTypes = {
	html: 'text/html; charset=utf-8',
	css: 'text/css; charset=utf-8',
	js: 'text/javascript; charset=utf-8',
	png: 'image/png',
	docx: 'application/msword',
	json: 'application/json; charset=utf-8',
	xml: 'application/xml; charset=utf-8',
	mp4: 'video/mp4',
}

module.exports = function createStaticHandler(staticDirName) {
	return async (req, res) => {
		if (req.method !== 'GET') {
			res.writeHead(405, { 'Content-Type': 'text/plain; charset=utf-8' })
			res.end('405 Method Not Allowed')
			return
		}

		try {
			let requestPath = req.url.split('?')[0]

			if (requestPath === '/') {
				const indexPath = path.join(__dirname, staticDirName, 'index.html')
				const data = await fs.readFile(indexPath)
				res.writeHead(200, { 'Content-Type': mimeTypes.html })
				res.end(data)
				return
			}

			let fsPath
			let isDirectoryView = false

			if (requestPath.startsWith('/static')) {
				const relativePath = requestPath.replace(/^\/static/, '') || '/'
				fsPath = path.join(__dirname, staticDirName, relativePath)
				isDirectoryView = true
			} else {
				fsPath = path.join(__dirname, staticDirName, requestPath)
			}

			const stat = await fs.stat(fsPath)

			if (stat.isDirectory()) {
				if (!isDirectoryView) {
					res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
					res.end('Not Found')
					return
				}

				const items = await fs.readdir(fsPath, { withFileTypes: true })

				const html = `
          <!DOCTYPE html>
          <html lang="ru">
          <head>
            <meta charset="UTF-8">
            <title>Содержимое ${requestPath}</title>
          </head>
          <body>
            <h1>Содержимое каталога ${requestPath}</h1>
            <ul>
              ${items
								.map(item => {
									const currentPath = `${requestPath}/${item.name}`.replace(
										/\/+/g,
										'/',
									)

									let href
									if (item.isDirectory()) {
										href = currentPath
									} else if (currentPath === '/static/index.html') {
										href = '/'
									} else {
										href = currentPath.replace(/^\/static/, '')
									}

									return `<li><a href="${href}">${item.name}${item.isDirectory() ? '/' : ''}</a></li>`
								})
								.join('')}
            </ul>
          </body>
          </html>
				`

				res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end(html)
				return
			}

			const ext = path.extname(fsPath).slice(1).toLowerCase()

			if (!mimeTypes[ext]) {
				res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
				res.end('Not Found')
				return
			}

			const data = await fs.readFile(fsPath)
			res.writeHead(200, { 'Content-Type': mimeTypes[ext] })
			res.end(data)
		} catch {
			res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
			res.end('Not Found')
		}
	}
}
