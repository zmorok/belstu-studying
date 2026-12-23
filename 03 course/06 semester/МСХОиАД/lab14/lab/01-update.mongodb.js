const database = 'Realtor_DB'
const types = 'types'
const services = 'services'

// Create a new database.
use(database)

// Create a new collection.
const cTypes = db.getCollection(types)
const cServices = db.getCollection(services)

cServices.updateOne({ service_id: 1 }, { $set: { price_value: 99 } })
cServices.updateMany({ city: 'Минск' }, { $set: { checked_by_admin: true } })
cServices.updateOne(
	{ service_id: 5 },
	{ $push: { amenities: 'Письменный стол' } },
)
