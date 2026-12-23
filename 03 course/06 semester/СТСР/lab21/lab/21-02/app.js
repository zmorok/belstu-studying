const crypto = require('node:crypto')
const express = require('express')
const passport = require('passport')
const { DigestStrategy } = require('passport-http')
const { findUser } = require('../common/findUser')

const PORT = 3002
const REALM = 'lab21 Digest'
const OPAQUE = crypto.randomBytes(16).toString('hex')
const app = express()

passport.use(
	new DigestStrategy(
		{
			realm: REALM,
			qop: 'auth',
			opaque: OPAQUE,
		},
		(username, done) => {
			const user = findUser(username)

			if (!user) {
				return done(null, false)
			}

			return done(null, user, user.password)
		},
		(params, done) => {
			return done(null, true)
		},
	),
)

app.use(passport.initialize())

app.get('/', (req, res) => {
	res.redirect('/resource')
})

// logout
app.get('/logout', (req, res) => {
	const nonce = crypto.randomBytes(16).toString('hex')
	res.set(
		'WWW-Authenticate',
		`Digest realm="${REALM}", qop="auth", nonce="${nonce}", opaque="${OPAQUE}"`,
	)
	res
		.status(401)
		.send(
			'DIGEST logout: credentials were rejected. Close the browser tab/window or enter another user.',
		)
})

// login
const digestAuth = passport.authenticate('digest', {
	session: false,
})

app.get('/login', digestAuth, (req, res) => {
	res.redirect('/resource')
})

// loginOnFailure
const redirectToLoginOnFailure = passport.authenticate('digest', {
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
	console.log(`21-02 DIGEST auth server started: http://localhost:${PORT}`)
})
