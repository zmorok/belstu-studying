const resultEl = document.getElementById('result')
const getVal = id => document.getElementById(id).value

async function sendRequest(method) {
  const url = '/api/Save-JSON'
  const options = { method }

  if (method === 'POST' || method === 'PUT') {
    options.headers = { 'Content-Type': 'application/json' }
    options.body = JSON.stringify({
      op: getVal('op'),
      x: Number(getVal('x')),
      y: Number(getVal('y')),
    })
  }

  try {
    const response = await fetch(url, options)
    const data = await response.text()

    if (!data) {
      resultEl.textContent = `HTTP ${response.status}`
      return
    }

    try {
      resultEl.textContent = JSON.stringify(JSON.parse(data), null, 2)
    } catch {
      resultEl.textContent = data
    }
  } catch (error) {
    resultEl.textContent = `Ошибка сети: ${error.message}`
  }
}

document.getElementById('btn-get').addEventListener('click', () => sendRequest('GET'))
document.getElementById('btn-post').addEventListener('click', () => sendRequest('POST'))
document.getElementById('btn-put').addEventListener('click', () => sendRequest('PUT'))
document.getElementById('btn-delete').addEventListener('click', () => sendRequest('DELETE'))
