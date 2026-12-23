const { users } = require('./users.json')

function findUser(username) {
  return users.find((user) => user.username === username) || null
}

function validateUser(username, password) {
  const user = findUser(username)

  if (!user || user.password !== password) {
    return null
  }

  return user
}

module.exports = {
  users,
  findUser,
  validateUser
}
