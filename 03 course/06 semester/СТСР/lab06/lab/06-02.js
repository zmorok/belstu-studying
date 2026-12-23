require('dotenv').config()
const http = require('http')
const fs = require('fs')
const path = require('path')
const querystring = require('querystring')
const nodemailer = require('nodemailer')

const transporter = nodemailer.createTransport({
	host: process.env.SMTP_HOST,
	port: Number(process.env.SMTP_PORT),
	secure: process.env.SMTP_SECURE === 'true',
	auth: {
		user: process.env.SMTP_USER,
		pass: process.env.SMTP_PASS,
	},
})

const escapeHtml = str =>
	String(str)
		.replace(/&/g, '&amp;')
		.replace(/</g, '&lt;')
		.replace(/>/g, '&gt;')
		.replace(/"/g, '&quot;')
		.replace(/'/g, '&#39;')

const server = http.createServer((req, res) => {
	if (req.method === 'GET' && req.url === '/') {
		const filePath = path.join(__dirname, '06-02.html')

		fs.readFile(filePath, 'utf8', (err, html) => {
			if (err) {
				res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' })
				res.end('Ошибка загрузки HTML-страницы')
				return
			}

			res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(html)
		})

		return
	}

	if (req.method === 'POST' && req.url === '/send') {
		let body = ''

		req.on('data', chunk => {
			body += chunk.toString()
		})

		req.on('end', async () => {
			try {
				const form = querystring.parse(body)

				const from = (form.from || '').trim()
				const to = (form.to || '').trim()
				const message = (form.message || '').trim()

				if (!from || !to || !message) {
					res.writeHead(400, { 'Content-Type': 'text/html; charset=utf-8' })
					res.end(`
						<h2>Ошибка: все поля должны быть заполнены</h2>
						<a href="/">Назад</a>
					`)
					return
				}

				const info = await transporter.sendMail({
					from: `"Node Mailer" <${process.env.SMTP_USER}>`,
					replyTo: from,
					to,
					subject: 'Сообщение из приложения 06-02',
					text: `Отправитель: ${from}\nПолучатель: ${to}\n\n${message}`,
					html: `
						<h2>Сообщение из приложения 06-02</h2>
						<p><b>Отправитель:</b> ${escapeHtml(from)}</p>
						<p><b>Получатель:</b> ${escapeHtml(to)}</p>
						<hr>
						<div>${escapeHtml(message).replace(/\n/g, '<br>')}</div>
					`,
				})

				res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end(`
					<h2>Письмо отправлено</h2>
					<p><b>Message ID:</b> ${escapeHtml(info.messageId)}</p>
					<a href="/">Отправить ещё одно письмо</a>
				`)
			} catch (err) {
				console.error(err)
				res.writeHead(500, { 'Content-Type': 'text/html; charset=utf-8' })
				res.end(`
					<h2>Ошибка отправки</h2>
					<pre>${escapeHtml(err.stack || err.message || String(err))}</pre>
					<a href="/">Назад</a>
				`)
			}
		})

		return
	}

	res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' })
	res.end('404 Not Found')
})

server.listen(process.env.PORT || 5000, () => {
	console.log(`Server started: http://localhost:${process.env.PORT || 5000}`)
})
