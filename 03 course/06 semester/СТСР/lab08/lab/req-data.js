const PORT = 3000
const HOST = `http://localhost:${PORT}`

const reqDataHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (parsedUrl.pathname !== '/req-data' || req.method !== 'POST') {
		return false
	}

	let html = ''

	let count = 0

	req.on('data', chunk => {
		count++

		const chunkStr = chunk.toString('utf-8')
		const first10 = chunkStr.slice(0, 10)

		html += `<p>Chunk #${count}: ${first10}</p>`
	})

	req.on('end', () => {
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<h1>/req-data</h1>
			<p>${html}</p>
		`)
	})

	return true
}

export default reqDataHandler
