const express = require('express')
const routes = require('./routes')
const { controllers } = require('./controllers/controller')
const { registerRoutes } = require('./router')

const app = express()

// req.body-to-json middleware
app.use(express.json())

registerRoutes(app, routes, controllers)

// fallback-middleware
app.use((req, res) => {
	res.status(404).json({ error: 'Route not found' })
})

const PORT = 3000

const server = app.listen(PORT, () => {
	console.log(`Express app started at http://localhost:${PORT}/`)
})
