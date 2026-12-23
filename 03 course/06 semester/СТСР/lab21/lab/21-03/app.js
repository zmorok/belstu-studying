const express = require('express')
const formAuth = require('./formAuth')

const PORT = 3003
const app = express()

app.use(express.urlencoded({ extended: false }))
app.use(formAuth.attachUser)

app.get('/', (req, res) => {
	res.redirect('/resource')
})

app.get('/login', (req, res) => {
	if (req.user) {
		return res.redirect('/resource')
	}

	res.type('html').send(formAuth.renderLoginForm())
})

app.post('/login', formAuth.login, (req, res) => {
	res.redirect('/resource')
})

app.get('/logout', formAuth.logout, (req, res) => {
	res.type('html').send(`<!doctype html>
<html lang="ru">
<head><meta charset="utf-8"><title>Logout</title></head>
<body>
  <p>FORMS logout выполнен.</p>
  <p><a href="/login">Войти снова</a></p>
</body>
</html>`)
})

app.get('/resource', formAuth.requireAuth, (req, res) => {
	res
		.type('text/plain')
		.send(`RESOURCE\nAuthenticated user: ${req.user.username}`)
})

app.use((req, res) => {
	res.status(404).type('text/plain').send('404 Not Found')
})

app.listen(PORT, () => {
	console.log(`21-03 FORMS auth server started: http://localhost:${PORT}`)
})
