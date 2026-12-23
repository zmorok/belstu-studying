const database = 'Realtor_DB'
const types = 'types'
const services = 'services'

use(database)

const cTypes = db.getCollection(types)
const cServices = db.getCollection(services)

// =======================
// УСЛОВНЫЕ ОПЕРАЦИИ
// =======================
const conditionalResults = [
	{
		title: 'Услуги с ценой больше 500 BYN',
		data: cServices
			.find({
				price_value: { $gt: 500 },
			})
			.toArray(),
	},
	{
		title: 'Услуги с ценой от 80 до 1000 BYN',
		data: cServices
			.find({
				price_value: { $gte: 80, $lte: 1000 },
			})
			.toArray(),
	},
	{
		title: 'Активные услуги с посуточной арендой',
		data: cServices
			.find({
				rental_mode: 'Посуточно',
				status_value: 'Активна',
			})
			.toArray(),
	},
]

// =======================
// ОПЕРАТОРЫ РАБОТЫ С МАССИВАМИ
// =======================
const arrayResults = [
	{
		title: 'Услуги, где среди удобств есть Wi-Fi',
		data: cServices
			.find({
				amenities: 'Wi-Fi',
			})
			.toArray(),
	},
	{
		title: 'Услуги, где есть Wi-Fi и Телевизор',
		data: cServices
			.find({
				amenities: { $all: ['Wi-Fi', 'Телевизор'] },
			})
			.toArray(),
	},
	{
		title: 'Услуги, у которых ровно 2 фотографии',
		data: cServices
			.find({
				photos: { $size: 2 },
			})
			.toArray(),
	},
]

// =======================
// $exists, $type, $regex
// =======================
const specialOperatorResults = [
	{
		title: 'Услуги, у которых есть поле discount_percent',
		data: cServices
			.find({
				discount_percent: { $exists: true },
			})
			.toArray(),
	},
	{
		title: 'Услуги, у которых price_value имеет числовой тип',
		data: cServices
			.find({
				price_value: { $type: 'number' },
			})
			.toArray(),
	},
	{
		title: 'Услуги, где в названии есть слово "квартира"',
		data: cServices
			.find({
				service_title: { $regex: 'квартира', $options: 'i' },
			})
			.toArray(),
	},
]

// =======================
// ПРОЕКЦИИ
// =======================
const projectionResults = [
	{
		title: 'Проекция: название, город, район, режим аренды, цена и залог',
		data: cServices
			.find(
				{},
				{
					_id: 0,
					service_title: 1,
					city: 1,
					district: 1,
					rental_mode: 1,
					price_value: 1,
					deposit_value: 1,
				},
			)
			.toArray(),
	},
	{
		title: 'Проекция активных услуг: название, город, цена',
		data: cServices
			.find(
				{ status_value: 'Активна' },
				{
					_id: 0,
					service_title: 1,
					city: 1,
					price_value: 1,
					status_value: 1,
				},
			)
			.toArray(),
	},
]

// =======================
// ОБЩИЙ ВЫВОД
// =======================
const output = {
	'Условные операции': conditionalResults,
	'Операторы работы с массивами': arrayResults,
	'$exists, $type, $regex': specialOperatorResults,
	Проекции: projectionResults,
}

output
