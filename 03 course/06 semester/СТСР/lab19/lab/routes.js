const routes = [
	{
		method: 'get',
		path: '/api/home/index',
		controller: 'home',
		action: 'index',
	},
	{
		method: 'get',
		path: '/api/students/findAll',
		controller: 'students',
		action: 'findAll',
	},
	{
		method: 'get',
		path: '/api/students/getById/:id',
		controller: 'students',
		action: 'getById',
	},
	{
		method: 'post',
		path: '/api/students/create',
		controller: 'students',
		action: 'create',
	},
	{
		method: 'put',
		path: '/api/students/update/:id',
		controller: 'students',
		action: 'update',
	},
	{
		method: 'delete',
		path: '/api/students/remove/:id',
		controller: 'students',
		action: 'remove',
	},
]

module.exports = routes
