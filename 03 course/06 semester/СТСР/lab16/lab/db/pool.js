const sql = require('mssql')

const dbConfig = {
	user: 'student',
	password: 'Pa$$w0rd',
	server: '80.94.224.209',
	database: 'DSZ',
	options: {
		encrypt: false,
		trustServerCertificate: true,
	},
}

let poolPromise = null

function getPool() {
	if (!poolPromise) poolPromise = sql.connect(dbConfig)
	return poolPromise
}

async function closePool() {
	if (poolPromise) {
		const pool = await poolPromise
		await pool.close()
		poolPromise = null
	}
}

module.exports = { sql, getPool, closePool }
