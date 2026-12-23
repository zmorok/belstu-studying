var util = require('util')
var ee = require('events')

var data = require('./data').data

function DB() {
	this.select = () => data
	this.insert = r => data.push(r)
	this.update = r => {
		const i = data.findIndex(x => x.id === r.id)
		if (i === -1) return false
		data[i] = r
		return true
	}
	this.delete = id => {
		const i = data.findIndex(x => x.id === id)
		if (i === -1) return false
		const removed = data.splice(i, 1)[0]
		return removed
	}
	this.commit = () => 'COMMIT IN DB'
}

util.inherits(DB, ee.EventEmitter)

exports.DB = DB
