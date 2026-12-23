const { Sequelize, DataTypes } = require('sequelize')

const sequelize = new Sequelize('DSZ', 'student', 'Pa$$w0rd', {
	host: '80.94.224.209',
	dialect: 'mssql',
	logging: false,
	dialectOptions: {
		options: {
			encrypt: false,
			trustServerCertificate: true,
		},
	},
})

const Faculty = sequelize.define(
	'Faculty',
	{
		FACULTY: {
			type: DataTypes.STRING,
			primaryKey: true,
			allowNull: false,
		},
		FACULTY_NAME: {
			type: DataTypes.STRING,
			allowNull: false,
		},
	},
	{
		tableName: 'FACULTY',
		timestamps: false,
		freezeTableName: true,
	},
)

const Pulpit = sequelize.define(
	'Pulpit',
	{
		PULPIT: {
			type: DataTypes.STRING,
			primaryKey: true,
			allowNull: false,
		},
		PULPIT_NAME: {
			type: DataTypes.STRING,
			allowNull: false,
		},
		FACULTY: {
			type: DataTypes.STRING,
			allowNull: false,
		},
	},
	{
		tableName: 'PULPIT',
		timestamps: false,
		freezeTableName: true,
	},
)

const Subject = sequelize.define(
	'Subject',
	{
		SUBJECT: {
			type: DataTypes.STRING,
			primaryKey: true,
			allowNull: false,
		},
		SUBJECT_NAME: {
			type: DataTypes.STRING,
			allowNull: false,
		},
		PULPIT: {
			type: DataTypes.STRING,
			allowNull: false,
		},
	},
	{
		tableName: 'SUBJECT',
		timestamps: false,
		freezeTableName: true,
	},
)

const AuditoriumType = sequelize.define(
	'AuditoriumType',
	{
		AUDITORIUM_TYPE: {
			type: DataTypes.STRING,
			primaryKey: true,
			allowNull: false,
		},
		AUDITORIUM_TYPENAME: {
			type: DataTypes.STRING,
			allowNull: false,
		},
	},
	{
		tableName: 'AUDITORIUM_TYPE',
		timestamps: false,
		freezeTableName: true,
	},
)

const Auditorium = sequelize.define(
	'Auditorium',
	{
		AUDITORIUM: {
			type: DataTypes.STRING,
			primaryKey: true,
			allowNull: false,
		},
		AUDITORIUM_NAME: {
			type: DataTypes.STRING,
			allowNull: false,
		},
		AUDITORIUM_CAPACITY: {
			type: DataTypes.INTEGER,
			allowNull: false,
		},
		AUDITORIUM_TYPE: {
			type: DataTypes.STRING,
			allowNull: false,
		},
	},
	{
		tableName: 'AUDITORIUM',
		timestamps: false,
		freezeTableName: true,
	},
)

const entities = {
	faculties: {
		model: Faculty,
		key: 'FACULTY',
		fields: ['FACULTY', 'FACULTY_NAME'],
	},

	pulpits: {
		model: Pulpit,
		key: 'PULPIT',
		fields: ['PULPIT', 'PULPIT_NAME', 'FACULTY'],
	},

	subjects: {
		model: Subject,
		key: 'SUBJECT',
		fields: ['SUBJECT', 'SUBJECT_NAME', 'PULPIT'],
	},

	auditoriumstypes: {
		model: AuditoriumType,
		key: 'AUDITORIUM_TYPE',
		fields: ['AUDITORIUM_TYPE', 'AUDITORIUM_TYPENAME'],
	},

	auditoriums: {
		model: Auditorium,
		key: 'AUDITORIUM',
		fields: [
			'AUDITORIUM',
			'AUDITORIUM_NAME',
			'AUDITORIUM_CAPACITY',
			'AUDITORIUM_TYPE',
		],
	},
}

module.exports = { sequelize, entities }
