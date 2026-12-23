const PORT = 3000
const HOST = `http://localhost:${PORT}`

const parameterHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)
	const pathname = parsedUrl.pathname

	// /parameter?x=10&y=5
	if (req.method === 'GET' && pathname === '/parameter') {
		const xRaw = parsedUrl.searchParams.get('x')
		const yRaw = parsedUrl.searchParams.get('y')

		if (xRaw === null || yRaw === null) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`
				<h1>Ошибка</h1>
				<p>Параметры x и y должны быть переданы в строке запроса.</p>
				<p>Пример: /parameter?x=10&y=5</p>
			`)
			return true
		}

		const x = Number(xRaw)
		const y = Number(yRaw)

		if (Number.isNaN(x) || Number.isNaN(y)) {
			res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`
				<h1>Ошибка</h1>
				<p>Параметры x и y должны быть числовыми.</p>
				<p>Получено: x = ${xRaw}, y = ${yRaw}</p>
			`)
			return true
		}

		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>/parameter?x=&y=</h1>
			<p>x = ${x}</p>
			<p>y = ${y}</p>
			<p>x + y = ${x + y}</p>
			<p>x - y = ${x - y}</p>
			<p>x * y = ${x * y}</p>
			<p>x / y = ${y !== 0 ? x / y : 'деление на ноль невозможно'}</p>
		`)
		return true
	}

	// /parameter/x/y
	const parts = parsedUrl.pathname.split('/').filter(Boolean)
	if (req.method === 'GET' && parts.length === 3 && parts[0] === 'parameter') {
		const xRaw = parts[1]
		const yRaw = parts[2]

		const x = Number(xRaw)
		const y = Number(yRaw)

		if (!Number.isNaN(x) && !Number.isNaN(y)) {
			res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`
				<h1>/parameter/x/y</h1>
				<p>x = ${x}</p>
				<p>y = ${y}</p>
				<p>x + y = ${x + y}</p>
				<p>x - y = ${x - y}</p>
				<p>x * y = ${x * y}</p>
				<p>x / y = ${y !== 0 ? x / y : 'деление на ноль невозможно'}</p>
			`)
			return true
		}

		res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>Ошибка</h1>
			<p>x и y не являются числовыми значениями.</p>
			<p>URI: ${req.url}</p>
		`)
		return true
	}

	return false
}

export default parameterHandler
