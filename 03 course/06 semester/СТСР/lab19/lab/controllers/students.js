const studentsModel = require('../models/studentsModel')

const findAll = (req, res) => {
	const students = studentsModel.findAll()
	res.json(students)
}

const getById = (req, res) => {
	let id = req.params.id
	if (!Number(req.params.id)) {
		return res.status(400).json({ error: `Incorrect param for id '${id}'.` })
	}

	const student = studentsModel.findById(req.params.id)

	if (!student) {
		return res.status(404).json({ error: `Student with id '${id}' not found.` })
	}

	res.json(student)
}

const create = (req, res) => {
	const { name, class: studentClass, telephone } = req.body ?? {}
	if (!name || !studentClass || !telephone) {
		return res.status(400).json({
			error: 'Fields "name" and "class" and "telephone" are required.',
		})
	}
	const student = studentsModel.insert({ name, class: studentClass, telephone })
	res.status(201).json({ message: 'Student created', student })
}

const update = (req, res) => {
	const student = studentsModel.update(req.params.id, req.body ?? {})
	if (!student) {
		return res.status(404).json({ error: 'Student not found' })
	}
	res.json({ message: 'Student updated', student })
}

const remove = (req, res) => {
	const student = studentsModel.remove(req.params.id)
	if (!student) {
		return res.status(404).json({ error: 'Student not found' })
	}
	res.json({ message: 'Student deleted', student })
}

module.exports = {
	findAll,
	getById,
	create,
	update,
	remove,
}
