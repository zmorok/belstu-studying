require('dotenv').config()
const nodemailer = require('nodemailer')

const RECEIVER_EMAIL = process.env.RECEIVER_EMAIL

const transporter = nodemailer.createTransport({
	host: process.env.SMTP_HOST,
	port: Number(process.env.SMTP_PORT),
	secure: process.env.SMTP_SECURE === 'true',
	auth: {
		user: process.env.SMTP_USER,
		pass: process.env.SMTP_PASS,
	},
})

async function send(message) {
	if (typeof message !== 'string' || message.trim() === '') {
		throw new Error('Параметр message должен быть непустой строкой')
	}

	if (!RECEIVER_EMAIL) {
		throw new Error('Не задан RECEIVER_EMAIL в .env')
	}

	const info = await transporter.sendMail({
		from: `"m0603 module" <${process.env.SMTP_USER}>`,
		to: RECEIVER_EMAIL,
		subject: 'Сообщение из модуля m0603',
		text: message,
		html: `<p>${message.replace(/\n/g, '<br>')}</p>`,
	})

	return info
}

module.exports = { send }
