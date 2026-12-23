let students = [
	{
		id: 1,
		name: { first: 'Ivan', last: 'Ivanovich', surname: 'Ivanov' },
		class: 'A',
		telephone: '+12345678',
	},
	{
		id: 2,
		name: { first: 'Oleg', last: 'Petrovich', surname: 'Krasni' },
		class: 'A',
		telephone: '+87654321',
	},
]

const findAll = () => students
const findById = id => students.find(s => s.id === Number(id))
const insert = data => {
	const s = {
		id: Math.max(0, ...students.map(student => student.id)) + 1,
		name: {
			first: data.name.first,
			last: data.name.last,
			surname: data.name.surname,
		},
		class: data.class,
		telephone: data.telephone,
	}
	students.push(s)
	return s
}
const update = (id, data) => {
	const s = findById(id)
	if (!s) return null
	if (data.name?.first !== undefined) s.name.first = data.name.first
	if (data.name?.last !== undefined) s.name.last = data.name.last
	if (data.name?.surname !== undefined) s.name.surname = data.name.surname
	if (data.class !== undefined) s.class = data.class
	if (data.telephone !== undefined) s.telephone = data.telephone
	return s
}

const remove = id => {
	const i = students.findIndex(s => s.id === Number(id))
	if (i === -1) return null
	const deleted = students.splice(i, 1)
	return deleted[0]
}

module.exports = {
	findAll,
	findById,
	insert,
	update,
	remove,
}
