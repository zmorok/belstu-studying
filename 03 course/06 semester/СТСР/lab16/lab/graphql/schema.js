const fs = require('fs')
const path = require('path')
const { buildSchema } = require('graphql')

const schemaPath = path.join(__dirname, 'schema.gql')
const schemaText = fs.readFileSync(schemaPath, 'utf8')

const schema = buildSchema(schemaText)

module.exports = schema
