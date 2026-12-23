const PORT = 3000
const HOST = `http://localhost:${PORT}`

const jsonHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (parsedUrl.pathname !== '/json' || req.method !== 'POST') {
		return false
	}

	let body = ''

	req.on('data', chunk => {
		body += chunk.toString('utf-8')
	})

	req.on('end', () => {
		try {
			const data = JSON.parse(body)

			const responseData = {
				_comment: 'Ответ. Лабораторная работа 8/10',
				x_plus_y: Number(data.x) + Number(data.y),
				Concat_s_o:
					`${data.s}: ${data.o?.surname ?? ''} ${data.o?.name ?? ''}`.trim(),
				Length_m: Array.isArray(data.m) ? data.m.length : 0,
			}

			res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' })
			res.end(JSON.stringify(responseData, null, 2))
		} catch (err) {
			res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' })
			res.end(JSON.stringify({ error: 'Некорректный JSON' }, null, 2))
		}
	})

	return true
}

export default jsonHandler
