const PORT = 3000
const HOST = `http://localhost:${PORT}`

function escapeHtml(value) {
	return String(value)
		.replaceAll('&', '&amp;')
		.replaceAll('<', '&lt;')
		.replaceAll('>', '&gt;')
		.replaceAll('"', '&quot;')
		.replaceAll("'", '&#39;')
}

const formParameterHandler = (req, res) => {
	const parsedUrl = new URL(req.url, HOST)

	if (parsedUrl.pathname !== '/formparameter') {
		return false
	}

	if (req.method === 'GET') {
		res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
		res.end(`
			<!DOCTYPE html>
			<html lang="ru">
			<head>
				<meta charset="UTF-8">
				<title>Form Parameter</title>
			</head>
			<body>
				<h1>/formparameter</h1>

				<form method="POST" action="/formparameter">
					<p>
						<label>
							Text:
							<input type="text" name="textField">
						</label>
					</p>

					<p>
						<label>
							Number:
							<input type="number" name="numberField">
						</label>
					</p>

					<p>
						<label>
							Date:
							<input type="date" name="dateField">
						</label>
					</p>

					<p>
						<label>
							Checkbox:
							<input type="checkbox" name="checkField" value="on">
						</label>
					</p>

					<p>
						Radiobutton:
						<label>
							<input type="radio" name="radioField" value="A"> A
						</label>
						<label>
							<input type="radio" name="radioField" value="B"> B
						</label>
					</p>

					<p>
						<label>
							Textarea:<br>
							<textarea name="textAreaField" rows="4" cols="40"></textarea>
						</label>
					</p>

					<p>
						<input type="submit" name="submitAction" value="save">
						<input type="submit" name="submitAction" value="send">
					</p>
				</form>
			</body>
			</html>
		`)
		return true
	}

	if (req.method === 'POST') {
		let body = ''

		req.on('data', chunk => {
			body += chunk.toString('utf-8')
		})

		req.on('end', () => {
			const formData = new URLSearchParams(body)

			const textField = formData.get('textField') ?? ''
			const numberField = formData.get('numberField') ?? ''
			const dateField = formData.get('dateField') ?? ''
			const checkField = formData.get('checkField') ?? 'off'
			const radioField = formData.get('radioField') ?? ''
			const textAreaField = formData.get('textAreaField') ?? ''
			const submitAction = formData.get('submitAction') ?? ''

			res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' })
			res.end(`
				<!DOCTYPE html>
				<html lang="ru">
				<head>
					<meta charset="UTF-8">
					<title>Form Result</title>
				</head>
				<body>
					<h1>Полученные параметры</h1>

					<p>textField = ${escapeHtml(textField)}</p>
					<p>numberField = ${escapeHtml(numberField)}</p>
					<p>dateField = ${escapeHtml(dateField)}</p>
					<p>checkField = ${escapeHtml(checkField)}</p>
					<p>radioField = ${escapeHtml(radioField)}</p>
					<p>textAreaField = ${escapeHtml(textAreaField)}</p>
					<p>submitAction = ${escapeHtml(submitAction)}</p>
				</body>
				</html>
			`)
		})

		return true
	}

	res.writeHead(405, { 'Content-Type': 'text/html; charset=utf-8' })
	res.end('<h1>405 Method Not Allowed</h1>')
	return true
}

export default formParameterHandler
