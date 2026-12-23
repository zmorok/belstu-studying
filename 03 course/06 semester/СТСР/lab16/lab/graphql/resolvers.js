const { sql, getPool } = require('../db/pool')

const root = {
	async getFaculties({ faculty }) {
		const pool = await getPool()
		const request = pool.request()

		if (faculty) {
			request.input('faculty', sql.NVarChar, faculty)

			const result = await request.query(`
				SELECT FACULTY as faculty, FACULTY_NAME as faculty_name
				FROM FACULTY
				WHERE FACULTY = @faculty
			`)

			return result.recordset
		}

		const result = await request.query(`
			SELECT FACULTY as faculty, FACULTY_NAME as faculty_name
			FROM FACULTY
		`)

		return result.recordset
	},

	async getPulpits({ pulpit }) {
		const pool = await getPool()
		const request = pool.request()

		if (pulpit) {
			request.input('pulpit', sql.NVarChar, pulpit)

			const result = await request.query(`
				SELECT 
					PULPIT as pulpit,
					PULPIT_NAME as pulpit_name,
					FACULTY as faculty
				FROM PULPIT
				WHERE PULPIT = @pulpit
			`)

			return result.recordset
		}

		const result = await request.query(`
			SELECT 
				PULPIT as pulpit,
				PULPIT_NAME as pulpit_name,
				FACULTY as faculty
			FROM PULPIT
		`)

		return result.recordset
	},

	async getTeachers({ teacher }) {
		const pool = await getPool()
		const request = pool.request()

		if (teacher) {
			request.input('teacher', sql.NVarChar, teacher)

			const result = await request.query(`
				SELECT 
					TEACHER as teacher,
					TEACHER_NAME as teacher_name,
					PULPIT as pulpit
				FROM TEACHER
				WHERE TEACHER = @teacher
			`)

			return result.recordset
		}

		const result = await request.query(`
			SELECT 
				TEACHER as teacher,
				TEACHER_NAME as teacher_name,
				PULPIT as pulpit
			FROM TEACHER
		`)

		return result.recordset
	},

	async getSubjects({ subject }) {
		const pool = await getPool()
		const request = pool.request()

		if (subject) {
			request.input('subject', sql.NVarChar, subject)

			const result = await request.query(`
				SELECT 
					SUBJECT as subject,
					SUBJECT_NAME as subject_name,
					PULPIT as pulpit
				FROM SUBJECT
				WHERE SUBJECT = @subject
			`)

			return result.recordset
		}

		const result = await request.query(`
			SELECT 
				SUBJECT as subject,
				SUBJECT_NAME as subject_name,
				PULPIT as pulpit
			FROM SUBJECT
		`)

		return result.recordset
	},

	async setFaculty({ faculty }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('faculty', sql.NVarChar, faculty.faculty)
		request.input('faculty_name', sql.NVarChar, faculty.faculty_name)

		const check = await request.query(`
			SELECT FACULTY
			FROM FACULTY
			WHERE FACULTY = @faculty
		`)

		if (check.recordset.length > 0) {
			await request.query(`
				UPDATE FACULTY
				SET FACULTY_NAME = @faculty_name
				WHERE FACULTY = @faculty
			`)
		} else {
			await request.query(`
				INSERT INTO FACULTY(FACULTY, FACULTY_NAME)
				VALUES (@faculty, @faculty_name)
			`)
		}

		return faculty
	},

	async setPulpit({ pulpit }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('pulpit', sql.NVarChar, pulpit.pulpit)
		request.input('pulpit_name', sql.NVarChar, pulpit.pulpit_name)
		request.input('faculty', sql.NVarChar, pulpit.faculty)

		const check = await request.query(`
			SELECT PULPIT
			FROM PULPIT
			WHERE PULPIT = @pulpit
		`)

		if (check.recordset.length > 0) {
			await request.query(`
				UPDATE PULPIT
				SET PULPIT_NAME = @pulpit_name,
					FACULTY = @faculty
				WHERE PULPIT = @pulpit
			`)
		} else {
			await request.query(`
				INSERT INTO PULPIT(PULPIT, PULPIT_NAME, FACULTY)
				VALUES (@pulpit, @pulpit_name, @faculty)
			`)
		}

		return pulpit
	},

	async setTeacher({ teacher }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('teacher', sql.NVarChar, teacher.teacher)
		request.input('teacher_name', sql.NVarChar, teacher.teacher_name)
		request.input('pulpit', sql.NVarChar, teacher.pulpit)

		const check = await request.query(`
			SELECT TEACHER
			FROM TEACHER
			WHERE TEACHER = @teacher
		`)

		if (check.recordset.length > 0) {
			await request.query(`
				UPDATE TEACHER
				SET TEACHER_NAME = @teacher_name,
					PULPIT = @pulpit
				WHERE TEACHER = @teacher
			`)
		} else {
			await request.query(`
				INSERT INTO TEACHER(TEACHER, TEACHER_NAME, PULPIT)
				VALUES (@teacher, @teacher_name, @pulpit)
			`)
		}

		return teacher
	},

	async setSubject({ subject }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('subject', sql.NVarChar, subject.subject)
		request.input('subject_name', sql.NVarChar, subject.subject_name)
		request.input('pulpit', sql.NVarChar, subject.pulpit)

		const check = await request.query(`
			SELECT SUBJECT
			FROM SUBJECT
			WHERE SUBJECT = @subject
		`)

		if (check.recordset.length > 0) {
			await request.query(`
				UPDATE SUBJECT
				SET SUBJECT_NAME = @subject_name,
					PULPIT = @pulpit
				WHERE SUBJECT = @subject
			`)
		} else {
			await request.query(`
				INSERT INTO SUBJECT(SUBJECT, SUBJECT_NAME, PULPIT)
				VALUES (@subject, @subject_name, @pulpit)
			`)
		}

		return subject
	},

	async delFaculty({ faculty }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('faculty', sql.NVarChar, faculty)

		const result = await request.query(`
			DELETE FROM FACULTY
			WHERE FACULTY = @faculty
		`)

		return result.rowsAffected[0] > 0
	},

	async delPulpit({ pulpit }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('pulpit', sql.NVarChar, pulpit)

		const result = await request.query(`
			DELETE FROM PULPIT
			WHERE PULPIT = @pulpit
		`)

		return result.rowsAffected[0] > 0
	},

	async delTeacher({ teacher }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('teacher', sql.NVarChar, teacher)

		const result = await request.query(`
			DELETE FROM TEACHER
			WHERE TEACHER = @teacher
		`)

		return result.rowsAffected[0] > 0
	},

	async delSubject({ subject }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('subject', sql.NVarChar, subject)

		const result = await request.query(`
			DELETE FROM SUBJECT
			WHERE SUBJECT = @subject
		`)

		return result.rowsAffected[0] > 0
	},

	async getTeachersByFaculty({ faculty }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('faculty', sql.NVarChar, faculty)

		const result = await request.query(`
			SELECT 
				t.TEACHER as teacher,
				t.TEACHER_NAME as teacher_name,
				t.PULPIT as pulpit
			FROM TEACHER t
			INNER JOIN PULPIT p ON t.PULPIT = p.PULPIT
			WHERE p.FACULTY = @faculty
		`)

		return result.recordset
	},

	async getSubjectsByFaculties({ faculty }) {
		const pool = await getPool()
		const request = pool.request()

		request.input('faculty', sql.NVarChar, faculty)

		const pulpitsResult = await request.query(`
			SELECT 
				PULPIT as pulpit,
				PULPIT_NAME as pulpit_name,
				FACULTY as faculty
			FROM PULPIT
			WHERE FACULTY = @faculty
		`)

		const pulpits = pulpitsResult.recordset

		for (const pulpit of pulpits) {
			const subjectRequest = pool.request()
			subjectRequest.input('pulpit', sql.NVarChar, pulpit.pulpit)

			const subjectsResult = await subjectRequest.query(`
				SELECT 
					SUBJECT as subject,
					SUBJECT_NAME as subject_name,
					PULPIT as pulpit
				FROM SUBJECT
				WHERE PULPIT = @pulpit
			`)

			pulpit.subjects = subjectsResult.recordset
		}

		return pulpits
	},
}

module.exports = root
