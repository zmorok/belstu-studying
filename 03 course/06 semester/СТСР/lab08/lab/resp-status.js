const PORT = 3000
const HOST = `http://localhost:${PORT}`

const respStatusHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (req.method !== 'GET' || parsedUrl.pathname !== '/resp-status') {
		return false
	}

	const codeRaw = parsedUrl.searchParams.get('code')
	const mess = parsedUrl.searchParams.get('mess')

	if (codeRaw === null || mess === null) {
		res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>Ошибка</h1>
			<p>Нужно передать параметры code и mess.</p>
			<p>Пример: /resp-status?code=404&mess=Not Found</p>
		`)
		return true
	}

	const code = Number(codeRaw)

	if (!Number.isInteger(code) || code < 100 || code > 599) {
		res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>Ошибка</h1>
			<p>Параметр code должен быть целым числом в диапазоне 100-599.</p>
			<p>Получено: ${codeRaw}</p>
		`)
		return true
	}

	res.statusCode = code
	res.statusMessage = mess
	res.setHeader('Content-Type', 'text/html; charset=utf-8')

	res.end(`
		<h1>/resp-status</h1>
		<p>Статус: ${code}</p>
		<p>Пояснение: ${mess}</p>
	`)

	return true
}

export default respStatusHandler
