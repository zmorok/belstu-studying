const PORT = 3000
const HOST = `http://localhost:${PORT}`

const closeHandler = (req, res, server) => {
	const parsedUrl = new URL(req.url, HOST)

	if (req.method !== 'GET' || parsedUrl.pathname !== '/close') {
		return false
	}

	res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
	res.end(`
		<h1>Сервер будет остановлен через 10 секунд...</h1>
	`)

	console.log('Запрос /close получен. Сервер остановится через 10 секунд.')

	setTimeout(() => {
		server.close(() => {
			console.log('Сервер остановлен.')
		})
	}, 10000)

	return true
}

export default closeHandler
