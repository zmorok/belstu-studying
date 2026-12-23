var http = require('http')
var url = require('url')
var fs = require('fs')

var DB = require('./DB')

var db = new DB.DB()

const stats = {
	started: false,
	timer: null,
	startTime: null,
	finishTime: null,
	methods: {
		GET: 0,
		POST: 0,
		PUT: 0,
		DELETE: 0,
	},
	requests: 0,
	commits: 0,
}

function resetStats() {
	stats.requests = 0
	stats.methods.GET = 0
	stats.methods.POST = 0
	stats.methods.PUT = 0
	stats.methods.DELETE = 0
	stats.commits = 0
	stats.startTime = new Date()
}

function getStatsResult() {
	return {
		start: stats.startTime ? stats.startTime.toISOString() : null,
		finish: stats.started
			? null
			: stats.finishTime
				? stats.finishTime.toISOString()
				: null,
		requests:
			stats.methods.GET +
			stats.methods.POST +
			stats.methods.PUT +
			stats.methods.DELETE,
		commits: stats.commits,
	}
}

function printStats() {
	if (!stats.started) {
		console.log('Сбор статистики не выполняется')
		return
	}

	const finishTime = new Date()
	console.log('\n--- СТАТИСТИКА ---')
	console.log(`Начало: ${stats.startTime.toLocaleString()}`)
	console.log(`Окончание: ${finishTime.toLocaleString()}`)
	console.log(`Всего запросов: ${stats.requests}`)
	console.log(`GET: ${stats.methods.GET}`)
	console.log(`POST: ${stats.methods.POST}`)
	console.log(`PUT: ${stats.methods.PUT}`)
	console.log(`DELETE: ${stats.methods.DELETE}`)
	console.log(`COMMIT: ${stats.commits}`)
	console.log('------------------')
}

function stopStatsCollection() {
	if (stats.timer) {
		clearTimeout(stats.timer)
		stats.timer = null
	}
	if (stats.started) {
		printStats()
		stats.started = false
	}
}

const prompt = () => {
	process.stdout.write(`->`)
}

let shutdownTimer = null
let commitInterval = null

process.stdin.setEncoding('utf8')
process.stdin.on('readable', () => {
	let chunk = null
	while ((chunk = process.stdin.read()) != null) {
		if (!chunk) {
			prompt()
			continue
		}

		const [command, arg] = chunk.split(/\s+/)

		switch (command) {
			case 'sd': {
				if (shutdownTimer) {
					clearTimeout(shutdownTimer)
					shutdownTimer = null
				}

				console.log(`sd: '${command}', arg:'${arg}'`)

				if (!arg) {
					console.log('Остановка сервера отменена')
					break
				}

				const seconds = parseInt(arg)
				if (isNaN(seconds) || seconds < 0) {
					console.log('Некорректный параметр для sd')
					break
				}

				shutdownTimer = setTimeout(() => {
					console.log(`Сервер остановлен через ${seconds} сек.`)

					if (commitInterval) clearInterval(commitInterval)
					stopStatsCollection()
					server.close(() => {
						console.log('HTTP server stopped')
						process.exit(0)
					})
				}, seconds * 1000)

				console.log(`Сервер будет остановлен через ${seconds} сек.`)
				break
			}

			case 'sc': {
				if (commitInterval) {
					clearInterval(commitInterval)
					commitInterval = null
				}

				if (!arg) {
					console.log('Периодический COMMIT остановлен')
					break
				}

				const seconds = parseInt(arg)
				if (isNaN(seconds) || seconds <= 0) {
					console.log('Некорректный параметр для sc')
					break
				}

				commitInterval = setInterval(() => {
					db.commit()
					if (stats.started) stats.commits++
				}, seconds * 1000)

				commitInterval.unref()

				console.log(`Периодический COMMIT запущен каждые ${seconds} сек.`)
				break
			}

			case 'ss': {
				if (!arg) {
					stopStatsCollection()
					console.log('Сбор статистики остановлен')
					stats.finishTime = new Date()
					break
				}

				const seconds = parseInt(arg)
				if (isNaN(seconds) || seconds <= 0) {
					console.log('Некорректный параметр для ss')
					break
				}

				stopStatsCollection()
				resetStats()
				stats.started = true

				stats.timer = setTimeout(() => {
					stats.finishTime = new Date()
					printStats()
					stats.started = false
					stats.timer = null
					prompt()
				}, seconds * 1000)

				stats.timer.unref()

				console.log(`Сбор статистики запущен на ${seconds} сек.`)
				break
			}

			default:
				console.log('Неизвестная команда')
		}

		prompt()
	}
})

db.on('GET', (req, res) => {
	console.log('EMMITING GET:\n\t')
	stats.methods.GET++
	res.end(JSON.stringify(db.select()))
})

db.on('POST', (req, res) => {
	console.log('EMMITING POST:\n\t')
	stats.methods.POST++

	let r = ''
	req.on('data', data => {
		r += data
	})
	req.on('end', () => {
		let row = JSON.parse(r)
		db.insert(row)
		res.end(JSON.stringify(row))
	})
})

db.on('PUT', (req, res) => {
	console.log('EMMITING PUT:\n\t')
	stats.methods.PUT++
	let r = ''
	req.on('data', data => {
		r += data
	})
	req.on('end', () => {
		let row = JSON.parse(r)
		db.update(row)
		res.end(JSON.stringify(row))
	})
})

db.on('DELETE', (req, res) => {
	console.log('EMMITING DELETE:\n\t')
	stats.methods.DELETE++

	let id = parseInt(url.parse(req.url, true).query.id)
	const r = db.delete(id)
	res.end(JSON.stringify(r))
})

db.on('COMMIT', (req, res) => {
	stats.commits++
	res.end(JSON.stringify({ message: db.commit() }))
})

const server = http.createServer((req, res) => {
	const pathname = url.parse(req.url).pathname

	if (pathname === '/api/db') {
		res.writeHead(200, { 'content-type': 'application/json; charset=utf-8' })
		return db.emit(req.method, req, res)
	}

	if (pathname === '/api/ss' && req.method === 'GET') {
		res.writeHead(200, { 'content-type': 'application/json; charset=utf-8' })
		if (stats.started) stats.methods.GET++
		return res.end(JSON.stringify(getStatsResult()))
	}

	if (pathname === '/') {
		const rc = fs.readFileSync('./05-01.html')
		res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' })
		return res.end(rc)
	}

	if (pathname === '/css.css') {
		const css = fs.readFileSync('./css.css')
		res.writeHead(200, { 'content-type': 'text/css; charset=utf-8' })
		return res.end(css)
	}
})

server.listen(5000, () => {
	console.log('http://localhost:5000')
	prompt()
})
