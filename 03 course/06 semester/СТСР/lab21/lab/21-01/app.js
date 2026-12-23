const express = require('express')
const passport = require('passport')
const { BasicStrategy } = require('passport-http')
const { validateUser } = require('../common/findUser')

const PORT = 3001
const REALM = 'lab21 Basic'
const app = express()

passport.use(
	new BasicStrategy({ realm: REALM }, (username, password, done) => {
		const user = validateUser(username, password)

		if (!user) {
			return done(null, false)
		}

		return done(null, user)
	}),
)

app.use(passport.initialize())

app.get('/', (req, res) => {
	res.redirect('/resource')
})

// logout
app.get('/logout', (req, res) => {
	res.set('WWW-Authenticate', `Basic realm="${REALM}"`)
	res
		.status(401)
		.send(
			'BASIC logout: credentials were rejected. Close the browser tab/window or enter another user.',
		)
})

// login
const basicAuth = passport.authenticate('basic', {
	session: false,
})

app.get('/login', basicAuth, (req, res) => {
	res.redirect('/resource')
})

// loginOnFailure
const redirectToLoginOnFailure = passport.authenticate('basic', {
	session: false,
	failureRedirect: '/login',
})

app.get('/resource', redirectToLoginOnFailure, (req, res) => {
	res
		.type('text/plain')
		.send(`RESOURCE\nAuthenticated user: ${req.user.username}`)
})

// fallback & listen
app.use((req, res) => {
	res.status(404).type('text/plain').send('404 Not Found')
})

app.listen(PORT, () => {
	console.log(`21-01 BASIC auth server started: http://localhost:${PORT}`)
})
