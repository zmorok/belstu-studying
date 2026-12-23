const JsonRPCServer = require('jsonrpc-server-http-nats')

const server = new JsonRPCServer()
const cfg = {
	host: '127.0.0.1',
	port: '3000',
}

server.on('sum', (params, res) => {
	let e = null

	try {
		const values = Array.isArray(params) ? params : Object.values(params)
		const r = values.reduce((acc, value) => acc + Number(value), 0)

		res(e, r)
	} catch (error) {
		e = 'Ошибка выполнения процедуры sum'
		res(e, null)
	}
})

server.on('mul', (params, res) => {
	let e = null

	try {
		const values = Array.isArray(params) ? params : Object.values(params)
		const r = values.reduce((acc, value) => acc * Number(value), 1)

		res(e, r)
	} catch (error) {
		e = 'Ошибка выполнения процедуры mul'
		res(e, null)
	}
})

server.on('div', (params, res) => {
	let e = null

	try {
		const { x, y } = params

		if (x === undefined || y === undefined) {
			e = 'Отсутствуют обязательные параметры x или y'
			return res(e, null)
		}

		const numX = Number(x)
		const numY = Number(y)

		if (isNaN(numX) || isNaN(numY)) {
			e = 'Параметры x и y должны быть числами'
			return res(e, null)
		}

		if (numY === 0) {
			e = 'Деление на ноль невозможно'
			return res(e, null)
		}

		const r = numX / numY
		res(e, r)
	} catch (error) {
		e = 'Ошибка выполнения процедуры div'
		res(e, null)
	}
})

server.on('proc', (params, res) => {
	let e = null

	try {
		const values = Array.isArray(params) ? params : Object.values(params)
		const [x, y] = values.map(Number)

		if (y === 0) {
			e = 'Деление на ноль невозможно'
			return res(e, null)
		}

		const r = (x / y) * 100
		res(e, r)
	} catch (error) {
		e = 'Ошибка выполнения процедуры proc'
		res(e, null)
	}
})

server.listenHttp(cfg, () => {
	console.log(`JSON-RPC server started on http://${cfg.host}:${cfg.port}`)
})
