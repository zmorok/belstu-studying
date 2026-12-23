const https = require('https')
const fs = require('fs')
const express = require('express')

const app = express()

app.get('/', (req, res) => {
	res.send(`
		<h1>LAB22 HTTPS Resource</h1>
		<p>Resource: DSZ</p>
		<p>CA: KMN</p>
		<p>CN Resource: RS-LAB22-DSZ</p>
		<p>Allowed domains: LAB22-DSZ, DSZ</p>
	`)
})

const options = {
	key: fs.readFileSync('./res/resource_dsz.key'),
	cert: fs.readFileSync('./res/resource_dsz.crt'),
}

https.createServer(options, app).listen(3443, '0.0.0.0', () => {
	console.log('HTTPS server started: https://LAB22-DSZ:3443')
})
