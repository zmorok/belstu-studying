/* global use, db */
// MongoDB Playground
// Use Ctrl+Space inside a snippet or a string literal to trigger completions.

const database = 'BSTU'
const faculties = 'faculty'
const pulpits = 'pulpit'

// Create a new database.
use(database)

// Create a new collection.
const collection1 = db.getCollection(faculties)
const collection2 = db.getCollection(pulpits)

const facultiesData = [
	{ _id: 1, faculty: 'ИЭ', faculty_name: 'Инженерно-экономический' },
	{ _id: 2, faculty: 'ИТ', faculty_name: 'Информационных технологий' },
]

const pulpitsData = [
	{
		_id: 1,
		pulpit: 'ИСиТ',
		pulpit_name: 'Информационных систем и технологий',
		faculty: 'ИТ',
	},
	{
		_id: 2,
		pulpit: 'ПИ',
		pulpit_name: 'Программной инженерии',
		faculty: 'ИТ',
	},
]

collection1.insertMany(facultiesData)
collection1.find({})

collection2.insertMany(pulpitsData)
collection2.find({})
