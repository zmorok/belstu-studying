fetch('/data/info.json')
	.then(response => {
		if (!response.ok) {
			throw new Error('Ошибка загрузки JSON')
		}
		return response.json()
	})
	.then(data => {
		document.getElementById('json-output').textContent = JSON.stringify(
			data,
			null,
			2,
		)
	})
	.catch(error => {
		document.getElementById('json-output').textContent = error.message
	})

fetch('/data/info.xml')
	.then(response => {
		if (!response.ok) {
			throw new Error('Ошибка загрузки XML')
		}
		return response.text()
	})
	.then(data => {
		document.getElementById('xml-output').textContent = data
	})
	.catch(error => {
		document.getElementById('xml-output').textContent = error.message
	})
