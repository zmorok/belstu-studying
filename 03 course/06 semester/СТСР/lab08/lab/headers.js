const PORT = 3000
const HOST = `http://localhost:${PORT}`

const headersHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)
	const pathname = parsedUrl.pathname

	// вывод заголовков request и response
	if (req.method === 'GET' && pathname === '/headers') {
		let textReq, textRes

		res.setHeader('X-MyHead', 'blalba')
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })

		textReq = Object.entries(req.headers)
			.map(([k, v]) => `<li><b>${k}</b>: ${v}</li>`)
			.join('')

		textRes = Object.entries(res.getHeaders())
			.map(([k, v]) => `<li><b>${k}</b>: ${v}</li>`)
			.join('')

		res.end(`
			<h1>Заголовки request</h1>
			<ul>${textReq}</ul>
      <h1>Заголовки response</h1>
			<ul>${textRes}</ul>
		`)
		return true
	}

	return false
}

export default headersHandler
