const PORT = 3000
const HOST = `http://localhost:${PORT}`

const socketHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (req.method !== 'GET' || parsedUrl.pathname !== '/socket') {
		return false
	}

	const clientIp = req.socket.remoteAddress
	const clientPort = req.socket.remotePort
	const serverIp = req.socket.localAddress
	const serverPort = req.socket.localPort

	res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
	res.end(`
		<h1>/socket</h1>
		<p>IP-адрес клиента: ${clientIp}</p>
		<p>Порт клиента: ${clientPort}</p>
		<p>IP-адрес сервера: ${serverIp}</p>
		<p>Порт сервера: ${serverPort}</p>
	`)

	return true
}

export default socketHandler
