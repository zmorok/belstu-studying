const PORT = 3000
const HOST = `http://localhost:${PORT}`

const connectionHandler = (req, res, server) => {
	const parsedUrl = new URL(req.url, HOST)
	const pathname = parsedUrl.pathname

	// вывод значения переменной keepAliveTimeout
	if (req.method === 'GET' && pathname === '/connection') {
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`<h1>/connection</h1>
            <p>Текущее значение KeepAliveTimeout = ${server.keepAliveTimeout}</p>`)

		return true
	}

	// изменение значения keepAliveTimeout через /connection/set=set
	const match = pathname.match(/^\/connection\/set=(\d+)$/)
	if (req.method === 'GET' && match) {
		const newValue = Number(match[1])

		if (!Number.isInteger(newValue) || newValue < 0) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end('<h1>Некорректное значение KeepAliveTimeout</h1>')
			return true
		}

		server.keepAliveTimeout = newValue

		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>/connection/set</h1>
			<p>Установлено новое значение параметра KeepAliveTimeout = ${server.keepAliveTimeout}</p>
		`)
		return true
	}

	return false
}

export default connectionHandler
