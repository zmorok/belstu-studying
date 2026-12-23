const { send } = require('./m0603')

send('Привет, это тест модуsdaadadsля m0603')
	.then(info => {
		console.log('Письмо отправлено')
		console.log('Message ID:', info.messageId)
	})
	.catch(err => {
		console.error('Ошибка отправки:')
		console.error(err.message)
	})
