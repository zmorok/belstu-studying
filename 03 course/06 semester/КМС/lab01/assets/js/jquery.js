(function (window) {
	function JQueryLite(selector) {
		if (typeof selector === 'string') {
			this.elements = Array.prototype.slice.call(
				document.querySelectorAll(selector),
			)
		} else if (selector instanceof Element || selector === window || selector === document) {
			this.elements = [selector]
		} else if (selector && selector.length) {
			this.elements = Array.prototype.slice.call(selector)
		} else {
			this.elements = []
		}
	}

	JQueryLite.prototype.each = function (callback) {
		this.elements.forEach(function (element, index) {
			callback.call(element, index, element)
		})
		return this
	}

	JQueryLite.prototype.animate = function (properties, duration, callback) {
		duration = typeof duration === 'number' ? duration : 400

		return this.each(function () {
			var element = this
			element.style.transition = 'all ' + duration + 'ms ease'

			requestAnimationFrame(function () {
				Object.keys(properties).forEach(function (property) {
					element.style[property] = properties[property]
				})
			})

			window.setTimeout(function () {
				element.style.transition = ''
				if (typeof callback === 'function') {
					callback.call(element)
				}
			}, duration)
		})
	}

	JQueryLite.prototype.on = function (eventName, handler) {
		return this.each(function () {
			this.addEventListener(eventName, handler)
		})
	}

	JQueryLite.prototype.css = function (properties) {
		return this.each(function () {
			var element = this
			Object.keys(properties).forEach(function (property) {
				element.style[property] = properties[property]
			})
		})
	}

	JQueryLite.prototype.addClass = function (className) {
		return this.each(function () {
			this.classList.add(className)
		})
	}

	JQueryLite.prototype.removeClass = function (className) {
		return this.each(function () {
			this.classList.remove(className)
		})
	}

	function $(selector) {
		return new JQueryLite(selector)
	}

	window.$ = window.jQuery = window.jQuery || $
})(window)
