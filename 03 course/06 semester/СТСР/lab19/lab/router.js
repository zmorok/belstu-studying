function registerRoutes(app, routes, controllers) {
	routes.forEach(route => {
		const controller = controllers[route.controller]

		if (!controller) {
			throw new Error(`Controller "${route.controller}" not found`)
		}

		const action = controller[route.action]
		if (!action) {
			throw new Error(
				`Action "${route.action}" not found in controller "${route.controller}"`,
			)
		}

		if (action.method.toLowerCase() !== route.method.toLowerCase()) {
			throw new Error(
				`Method mismatch for ${route.controller}.${route.action}: route uses ${route.method}, controller uses ${action.method}`,
			)
		}

		app[route.method.toLowerCase()](route.path, action.handler)
	})
}

module.exports = { registerRoutes }
