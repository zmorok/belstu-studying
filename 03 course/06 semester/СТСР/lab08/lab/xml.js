const PORT = 3000
const HOST = `http://localhost:${PORT}`

const xmlHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (parsedUrl.pathname !== '/xml' || req.method !== 'POST') {
		return false
	}

	let body = ''

	req.on('data', chunk => {
		body += chunk.toString('utf-8')
	})

	req.on('end', () => {
		try {
			const requestIdMatch = body.match(/<request\s+id\s*=\s*"([^"]+)"/i)
			const requestId = requestIdMatch ? requestIdMatch[1] : ''

			const xMatches = [...body.matchAll(/<x\s+value\s*=\s*"([^"]+)"\s*\/>/gi)]
			const mMatches = [...body.matchAll(/<m\s+value\s*=\s*"([^"]+)"\s*\/>/gi)]

			const xValues = xMatches.map(match => Number(match[1]))
			const mValues = mMatches.map(match => match[1])

			if (xValues.some(value => Number.isNaN(value))) {
				res.writeHead(400, { 'Content-Type': 'application/xml; charset=utf-8' })
				res.end(
					`
            <error>
              <message>Некорректные значения элементов x</message>
            </error>`.trim(),
				)
				return
			}

			const sum = xValues.reduce((acc, value) => acc + value, 0)
			const concat = mValues.join('')

			res.writeHead(200, { 'Content-Type': 'application/xml; charset=utf-8' })
			res.end(
				`
          <response id="33" request="${requestId}">
            <sum element="x" result="${sum}"/>
            <concat element="m" result="${concat}"/>
          </response>`.trim(),
			)
		} catch {
			res.writeHead(400, { 'Content-Type': 'application/xml; charset=utf-8' })
			res.end(
				`
          <error>
            <message>Некорректный XML</message>
          </error>`.trim(),
			)
		}
	})

	return true
}

export default xmlHandler
