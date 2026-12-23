import { useState } from 'react'
import './App.css'

function App() {
	const [op, setOp] = useState('add')
	const [x, setX] = useState('')
	const [y, setY] = useState('')
	const [result, setResult] = useState('Ожидание действий...')

	const sendRequest = async method => {
		const url = '/api/Save-JSON'
		const options = { method }

		if (method === 'POST' || method === 'PUT') {
			options.headers = { 'Content-Type': 'application/json' }
			options.body = JSON.stringify({ op, x: Number(x), y: Number(y) })
		}

		try {
			const response = await fetch(url, options)
			const data = await response.text()

			if (!data) {
				setResult(`HTTP ${response.status}`)
				return
			}

			try {
				const text = JSON.stringify(JSON.parse(data), null, 2)
				setResult(text)
			} catch {
				setResult(data)
			}
		} catch (error) {
			setResult(`Ошибка сети: ${error.message}`)
		}
	}

	return (
		<div className='container'>
			<h1>TDWA03-01 (React)</h1>
			<div className='inputs'>
				<select value={op} onChange={e => setOp(e.target.value)}>
					<option value='add'>Сложение (ADD)</option>
					<option value='sub'>Вычитание (SUB)</option>
					<option value='mul'>Умножение (MUL)</option>
					<option value='div'>Деление (DIV)</option>
				</select>
				<input
					type='number'
					value={x}
					onChange={e => setX(e.target.value)}
					placeholder='Значение X'
				/>
				<input
					type='number'
					value={y}
					onChange={e => setY(e.target.value)}
					placeholder='Значение Y'
				/>
			</div>

			<div className='actions'>
				<button className='btn btn-primary' onClick={() => sendRequest('GET')}>
					GET
				</button>
				<button className='btn btn-success' onClick={() => sendRequest('POST')}>
					POST
				</button>
				<button className='btn btn-warning' onClick={() => sendRequest('PUT')}>
					PUT
				</button>
				<button
					className='btn btn-danger'
					onClick={() => sendRequest('DELETE')}
				>
					DELETE
				</button>
			</div>

			<div className='response-panel'>
				<pre>{result}</pre>
			</div>
		</div>
	)
}

export default App
