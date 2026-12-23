const { Server } = require('rpc-websockets')

const PORT = 4000
const LOGIN = 'admin'
const PASSWORD = 'token'

const server = new Server({
	port: PORT,
	host: 'localhost',
})

console.log(`[SERVER] WS RPC сервер запущен на порту ${PORT}`)

function isNumber(value) {
	return typeof value === 'number' && Number.isFinite(value)
}

function validateNumbers(params) {
	return Array.isArray(params) && params.every(isNumber)
}

function fibSequence(n) {
	if (!Number.isInteger(n) || n < 1) {
		throw new Error('fib(n): n должно быть целым числом >= 1')
	}

	const result = []

	for (let i = 0; i < n; i++) {
		if (i === 0) result.push(0)
		else if (i === 1) result.push(1)
		else result.push(result[i - 1] + result[i - 2])
	}

	return result
}

function factorial(n) {
	if (!Number.isInteger(n) || n < 0) {
		throw new Error('fact(n): n должно быть целым числом >= 0')
	}

	let result = 1
	for (let i = 2; i <= n; i++) result *= i
	return result
}

server.setAuth(({ login, password }) => {
	return login === LOGIN && password === PASSWORD
})

server.register('square', params => {
	if (!validateNumbers(params)) {
		throw new Error('square: все параметры должны быть числами')
	}

	if (params.length === 1) {
		const [r] = params
		return Math.PI * r * r
	}

	if (params.length === 2) {
		const [a, b] = params
		return a * b
	}

	throw new Error(
		'square: ожидается 1 параметр (радиус) или 2 параметра (стороны прямоугольника)',
	)
})

server.register('sum', params => {
	if (!validateNumbers(params)) {
		throw new Error('sum: все параметры должны быть числами')
	}

	return params.reduce((acc, value) => acc + value, 0)
})

server.register('mul', params => {
	if (!validateNumbers(params)) {
		throw new Error('mul: все параметры должны быть числами')
	}

	return params.reduce((acc, value) => acc * value, 1)
})

server
	.register('fib', params => {
		if (!validateNumbers(params) || params.length !== 1) {
			throw new Error('fib: ожидается один числовой параметр')
		}

		return fibSequence(params[0])
	})
	.protected()

server
	.register('fact', params => {
		if (!validateNumbers(params) || params.length !== 1) {
			throw new Error('fact: ожидается один числовой параметр')
		}

		return factorial(params[0])
	})
	.protected()

server.on('connection', socket => {
	console.log(`[SERVER] Клиент подключён: ${socket._socket.remoteAddress}`)
})

server.on('disconnection', socket => {
	console.log(`[SERVER] Клиент отключён: ${socket._socket.remoteAddress}`)
})

server.on('socket-error', (socket, err) => {
	console.error('[SERVER] Ошибка сокета:', err.message)
})

server.on('error', err => {
	console.error('[SERVER] Ошибка сервера:', err.message)
})
