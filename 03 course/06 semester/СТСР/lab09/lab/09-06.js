import http from 'http'
import fs from 'fs'
import path from 'path'
import { fileURLToPath } from 'url'

const __filename = fileURLToPath(import.meta.url)
const __dirname = path.dirname(__filename)

const filePath = path.join(__dirname, 'MyFile.txt')
const fileContent = fs.readFileSync(filePath)

const boundary = '----MyBoundary123456'

const payloadStart =
	`--${boundary}\r\n` +
	`Content-Disposition: form-data; name="file"; filename="MyFile.txt"\r\n` +
	`Content-Type: text/plain\r\n\r\n`

const payloadEnd = `\r\n--${boundary}--\r\n`

const bodyBuffer = Buffer.concat([
	Buffer.from(payloadStart, 'utf-8'),
	fileContent,
	Buffer.from(payloadEnd, 'utf-8'),
])

const options = {
	hostname: 'localhost',
	port: 3000,
	path: '/upload',
	method: 'POST',
	headers: {
		'Content-Type': `multipart/form-data; boundary=${boundary}`,
		'Content-Length': bodyBuffer.length,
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

req.write(bodyBuffer)
req.end()
