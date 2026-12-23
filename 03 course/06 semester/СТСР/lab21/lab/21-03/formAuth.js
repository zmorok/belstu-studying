const crypto = require('node:crypto')
const { findUser, validateUser } = require('../common/findUser')

const COOKIE_NAME = 'lab21_form_auth'
const sessions = new Map()

function parseCookies(req) {
	const header = req.headers.cookie
	if (!header) return {}
	return header.split(';').reduce((cookies, item) => {
		const [rawName, ...rawValueParts] = item.trim().split('=')
		const name = decodeURIComponent(rawName)
		const value = decodeURIComponent(rawValueParts.join('='))
		cookies[name] = value
		return cookies
	}, {})
}

function serializeCookie(name, value, options = {}) {
	const parts = [`${encodeURIComponent(name)}=${encodeURIComponent(value)}`]
	if (options.maxAge !== undefined) parts.push(`Max-Age=${options.maxAge}`)
	if (options.httpOnly) parts.push('HttpOnly')
	if (options.sameSite) parts.push(`SameSite=${options.sameSite}`)
	if (options.path) parts.push(`Path=${options.path}`)
	return parts.join('; ')
}

function createSession(user) {
	const token = crypto.randomBytes(32).toString('hex')
	sessions.set(token, {
		username: user.username,
		createdAt: Date.now(),
	})
	return token
}

function destroySession(token) {
	if (token) sessions.delete(token)
}

// form authentication
function attachUser(req, res, next) {
	const cookies = parseCookies(req)
	const token = cookies[COOKIE_NAME]
	const session = sessions.get(token)

	if (session) {
		req.authToken = token
		req.user = findUser(session.username)
	}

	next()
}

function requireAuth(req, res, next) {
	if (!req.user) {
		return res.redirect('/login')
	}

	next()
}

function login(req, res, next) {
	const { username, password } = req.body || {}
	const user = validateUser(username, password)

	if (!user) {
		return res
			.status(401)
			.send(renderLoginForm('Неверное имя пользователя или пароль'))
	}

	const token = createSession(user)
	res.setHeader(
		'Set-Cookie',
		serializeCookie(COOKIE_NAME, token, {
			httpOnly: true,
			sameSite: 'Lax',
			path: '/',
			maxAge: 60 * 60,
		}),
	)

	req.user = user
	req.authToken = token
	next()
}

function logout(req, res, next) {
	destroySession(req.authToken || parseCookies(req)[COOKIE_NAME])
	res.setHeader(
		'Set-Cookie',
		serializeCookie(COOKIE_NAME, '', {
			httpOnly: true,
			sameSite: 'Lax',
			path: '/',
			maxAge: 0,
		}),
	)
	next()
}

function renderLoginForm(errorMessage = '') {
	const errorBlock = errorMessage
		? `<p class="error">${escapeHtml(errorMessage)}</p>`
		: ''

	return `<!doctype html>
<html lang="ru">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Lab 21-03 Forms Auth</title>
  <style>
    body { font-family: Arial, sans-serif; max-width: 520px; margin: 48px auto; line-height: 1.5; }
    form { display: grid; gap: 12px; padding: 20px; border: 1px solid #ddd; border-radius: 10px; }
    label { display: grid; gap: 6px; }
    input { padding: 9px; font: inherit; }
    button { padding: 10px 14px; font: inherit; cursor: pointer; }
    .error { color: #b00020; font-weight: bold; }
    .hint { color: #555; font-size: 14px; }
  </style>
</head>
<body>
  <h1>FORMS-аутентификация</h1>
  ${errorBlock}
  <form action="/login" method="post">
    <label>
      Имя пользователя
      <input name="username" autocomplete="username" required autofocus>
    </label>
    <label>
      Пароль
      <input name="password" type="password" autocomplete="current-password" required>
    </label>
    <button type="submit">Войти</button>
  </form>
  <p class="hint">Тестовые пользователи: dima/12345, admin/admin, student/qwerty.</p>
</body>
</html>`
}

function escapeHtml(value) {
	return String(value)
		.replaceAll('&', '&amp;')
		.replaceAll('<', '&lt;')
		.replaceAll('>', '&gt;')
		.replaceAll('"', '&quot;')
		.replaceAll("'", '&#039;')
}

module.exports = {
	attachUser,
	requireAuth,
	login,
	logout,
	renderLoginForm,
}
