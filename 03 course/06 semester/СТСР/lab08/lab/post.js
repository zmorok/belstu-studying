const postHandler = (req, res) => {
	const parsedUrl = new URL(req.url, 'http://localhost:3000')

	if (req.method !== 'POST' || parsedUrl.pathname !== '/post') {
		return false
	}

	let body = ''

	req.on('data', chunk => {
		body += chunk.toString('utf-8')
	})

	req.on('end', () => {
		const params = new URLSearchParams(body)

		const xRaw = params.get('x')
		const yRaw = params.get('y')
		const s = params.get('s')

		const x = Number(xRaw)
		const y = Number(yRaw)

		if (
			xRaw === null ||
			yRaw === null ||
			s === null ||
			Number.isNaN(x) ||
			Number.isNaN(y)
		) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`
				<h1>Ошибка</h1>
				<p>Ожидаются параметры x, y, s, где x и y — числа.</p>
			`)
			return
		}

		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>/post</h1>
			<p>x = ${x}</p>
			<p>y = ${y}</p>
			<p>s = ${s}</p>
			<p>x + y = ${x + y}</p>
		`)
	})

	return true
}

export default postHandler
