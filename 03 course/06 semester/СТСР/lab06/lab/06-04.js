const { send } = require('m0603-zmorok')

send('Привет, это тест модуля m0603-zmoprok')
	.then(info => {
		console.log('Письмо отправлено')
		console.log('Message ID:', info.messageId)
	})
	.catch(err => {
		console.error('Ошибка отправки:')
		console.error(err.message)
	})
