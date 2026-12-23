const homeController = require('./home')
const studentsController = require('./students')
const controllers = {
	home: {
		index: {
			method: 'GET',
			handler: homeController.index,
		},
	},

	students: {
		findAll: {
			method: 'GET',
			handler: studentsController.findAll,
		},

		getById: {
			method: 'GET',
			handler: studentsController.getById,
		},

		create: {
			method: 'POST',
			handler: studentsController.create,
		},

		update: {
			method: 'PUT',
			handler: studentsController.update,
		},

		remove: {
			method: 'DELETE',
			handler: studentsController.remove,
		},
	},
}

module.exports = { controllers }
