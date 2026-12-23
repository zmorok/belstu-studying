const index = (req, res) => {
	res.json({
		message: 'home controller, action index',
		pattern: 'MVC',
		routes: [
			'GET /api/home/index',
			'GET /api/students/findAll',
			'GET /api/students/getById/:id',
			'POST /api/students/create',
			'PUT /api/students/update/:id',
			'DELETE /api/students/remove/:id',
		],
	})
}

module.exports = { index }
