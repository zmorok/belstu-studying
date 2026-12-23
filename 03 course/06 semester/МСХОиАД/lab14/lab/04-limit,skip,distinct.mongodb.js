const database = 'Realtor_DB'
const types = 'types'
const services = 'services'

use(database)

const cTypes = db.getCollection(types)
const cServices = db.getCollection(services)

// =======================
// LIMIT / SKIP
// =======================
const limitSkipResults = [
	{
		title: 'Первые 3 услуги аренды: limit(3)',
		data: cServices.find().limit(3).toArray(),
	},
	{
		title: 'Пропущены первые 3 услуги, выведены следующие 3: skip(3).limit(3)',
		data: cServices.find().skip(3).limit(3).toArray(),
	},
]

// =======================
// DISTINCT
// =======================
const distinctResults = [
	{
		title: 'Уникальные города',
		data: cServices.distinct('city'),
	},
	{
		title: 'Уникальные режимы аренды',
		data: cServices.distinct('rental_mode'),
	},
	{
		title: 'Уникальные удобства',
		data: cServices.distinct('amenities'),
	},
]

// =======================
// AGGREGATE
// =======================
const aggregateResults = [
	{
		title: 'Средняя, минимальная и максимальная цена аренды по городам',
		data: cServices
			.aggregate([
				{
					$group: {
						_id: '$city',
						average_price: { $avg: '$price_value' },
						min_price: { $min: '$price_value' },
						max_price: { $max: '$price_value' },
						count_services: { $sum: 1 },
					},
				},
			])
			.toArray(),
	},
	{
		title: 'Группировка по виду жилья',
		data: cServices
			.aggregate([
				{
					$group: {
						_id: '$type_id',
						count_services: { $sum: 1 },
						average_area: { $avg: '$area_value' },
						average_price: { $avg: '$price_value' },
					},
				},
			])
			.toArray(),
	},
	{
		title: 'Группировка по нескольким ключам: город, режим аренды, вид жилья',
		data: cServices
			.aggregate([
				{
					$group: {
						_id: {
							city: '$city',
							rental_mode: '$rental_mode',
							type_id: '$type_id',
						},
						count_services: { $sum: 1 },
						average_price: { $avg: '$price_value' },
					},
				},
			])
			.toArray(),
	},
]

// =======================
// MATCH
// =======================
const matchResults = [
	{
		title: 'Непустой $match: активные посуточные услуги',
		data: cServices
			.aggregate([
				{
					$match: {
						status_value: 'Активна',
						rental_mode: 'Посуточно',
					},
				},
				{
					$group: {
						_id: '$city',
						count_services: { $sum: 1 },
						average_price: { $avg: '$price_value' },
					},
				},
			])
			.toArray(),
	},
	{
		title: 'Пустой $match: группировка всех услуг по режиму аренды',
		data: cServices
			.aggregate([
				{
					$match: {},
				},
				{
					$group: {
						_id: '$rental_mode',
						count_services: { $sum: 1 },
						average_price: { $avg: '$price_value' },
					},
				},
			])
			.toArray(),
	},
]

// =======================
// ОБЩИЙ РЕЗУЛЬТАТ
// =======================
const result = [
	{
		section: 'limit и skip',
		items: limitSkipResults,
	},
	{
		section: 'distinct',
		items: distinctResults,
	},
	{
		section: 'aggregate',
		items: aggregateResults,
	},
	{
		section: '$match',
		items: matchResults,
	},
]

result
