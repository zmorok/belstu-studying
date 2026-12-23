import http from 'http'
import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

const filePath = path.join(__dirname, 'MyFile.png')

const fileBuffer = fs.readFileSync(filePath)

const boundary = '----MyBoundary123456'

const header =
	`--${boundary}\r\n` +
	`Content-Disposition: form-data; name="file"; filename="MyFile.png"\r\n` +
	`Content-Type: image/png\r\n\r\n`

const footer = `\r\n--${boundary}--\r\n`

const body = Buffer.concat([
	Buffer.from(header, 'utf-8'),
	fileBuffer,
	Buffer.from(footer, 'utf-8'),
])

const options = {
	hostname: 'localhost',
	port: 3000,
	path: '/upload',
	method: 'POST',
	headers: {
		'Content-Type': `multipart/form-data; boundary=${boundary}`,
		'Content-Length': body.length,
	},
}

const req = http.request(options, res => {
	console.log(`Status code: ${res.statusCode}`)

	let data = ''

	res.on('data', chunk => {
		data += chunk.toString('utf-8')
	})

	res.on('end', () => {
		console.log('Response body:')
		console.log(data)
	})
})

req.on('error', err => {
	console.error('Request error:', err.message)
})

req.write(body)
req.end()
