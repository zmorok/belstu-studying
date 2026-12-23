const express = require('express')

const app = express()
const PORT = 40000

app.use(express.json())

let savedRequest = null

function calculate(op, x, y) {
	switch (op) {
		case 'add':
			return x + y
		case 'sub':
			return x - y
		case 'mul':
			return x * y
		case 'div':
			if (y === 0) {
				throw new Error('Division by zero')
			}
			return Math.trunc(x / y)
		default:
			throw new Error('Unknown operation')
	}
}

app.get('/NGINX-test', (req, res) => {
	if (savedRequest === null) return res.status(404).end()
	res.status(200).json(savedRequest)
})

app.post('/NGINX-test', (req, res) => {
	if (savedRequest !== null) return res.status(409).end()
	const { op, x, y } = req.body
	try {
		savedRequest = { op, x, y, result: calculate(op, x, y) }
		res.status(200).json(savedRequest)
	} catch {
		res.status(400).end()
	}
})

app.put('/NGINX-test', (req, res) => {
	if (savedRequest === null) return res.status(404).end()
	const { op, x, y } = req.body
	try {
		savedRequest = { op, x, y, result: calculate(op, x, y) }
		res.status(200).json(savedRequest)
	} catch {
		res.status(400).end()
	}
})

app.delete('/NGINX-test', (req, res) => {
	if (savedRequest === null) return res.status(404).end()
	savedRequest = null
	res.status(200).end()
})

app.listen(PORT, '127.0.0.1', () => {
	console.log(`TDWA01-01 started on http://localhost:${PORT}`)
})
