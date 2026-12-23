const database = 'Realtor_DB'
const types = 'types'
const services = 'services'

// Create a new database.
use(database)

// Create a new collection.
const cTypes = db.getCollection(types)
const cServices = db.getCollection(services)

console.log(`Количество всех услуг: ${cServices.countDocuments()}`)
console.log(`Количество всех видов услуг: ${cTypes.countDocuments()}`)

console.log(
	`Количество услуг в Минске: ${cServices.countDocuments({ city: 'Минск' })}`,
)

console.log(
	`Количество помесячных услуг: ${cServices.countDocuments({ rental_mode: 'Помесячно' })}`,
)
