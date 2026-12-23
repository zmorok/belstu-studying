const http = require('http')

let state = 'norm'
const allowed = ['norm', 'stop', 'test', 'idle']

const server = http.createServer((req, res) => {
	if (req.url == '/state' && req.method == 'GET') {
		res.writeHead('200', 'Content-Type: text/html')
		res.end('<h1>' + state + '</h1>')
	}
})

server.listen(5000, () => {
	console.log('http://localhost:5000/state')
	prompt()
})

const prompt = () => {
	process.stdout.write(`${state}->`)
}

process.stdin.setEncoding('utf8')
process.stdin.on('readable', () => {
	let chunk = null

	while ((chunk = process.stdin.read()) != null) {
		const data = String(chunk).trim()

		if (data == '') {
			prompt()
			continue
		}

		if (data == 'exit') {
			console.log('Shutdown')
			server.close(() => process.exit(0))
			return
		}

		if (allowed.includes(data)) {
			console.log(`reg = ${state} --> ${data}`)
			state = data
		}

		prompt()
	}
})
