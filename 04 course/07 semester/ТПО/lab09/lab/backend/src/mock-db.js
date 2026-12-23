export const SEED_USERS = [
  {
    id: 1,
    name: 'Иван Иванов',
    email: 'user1@example.com',
    age: 25,
    role: 'user',
    secretNotes: 'Личные заметки Ивана',
  },
  {
    id: 2,
    name: 'Анна Смирнова',
    email: 'user2@example.com',
    age: 30,
    role: 'user',
    secretNotes: 'Личные заметки Анны',
  },
  {
    id: 3,
    name: 'Петр Петров',
    email: 'user3@example.com',
    age: 22,
    role: 'user',
    secretNotes: 'Личные заметки Петра',
  },
  {
    id: 4,
    name: 'Елена Кузнецова',
    email: 'user4@example.com',
    age: 28,
    role: 'user',
    secretNotes: 'Личные заметки Елены',
  },
  {
    id: 5,
    name: 'Сергей Морозов',
    email: 'user5@example.com',
    age: 35,
    role: 'user',
    secretNotes: 'Личные заметки Сергея',
  },
  {
    id: 999,
    name: 'Администратор',
    email: 'admin@example.com',
    age: 40,
    role: 'admin',
    secretNotes: 'Заметки администратора',
  },
];

export const MOCK_ACCOUNTS = [
  {
    email: 'user1@example.com',
    password: 'password123',
    token: 'user1-token',
    userId: 1,
    role: 'user',
  },
  {
    email: 'user2@example.com',
    password: 'password123',
    token: 'user2-token',
    userId: 2,
    role: 'user',
  },
  {
    email: 'admin@example.com',
    password: 'admin123',
    token: 'admin-token',
    userId: 999,
    role: 'admin',
  },
];

export class MockDatabase {
  constructor() {
    this.reset();
  }

  reset() {
    this.users = JSON.parse(JSON.stringify(SEED_USERS));
    this.nextId = 100;
  }

  findAll({ page = 1, limit = 10 } = {}) {
    const total = this.users.length;
    const startIndex = (page - 1) * limit;
    const items = startIndex >= total ? [] : this.users.slice(startIndex, startIndex + limit);
    return {
      items: items.map(({ secretNotes, ...publicUser }) => publicUser),
      total,
      page: Number(page),
      limit: Number(limit),
    };
  }

  findById(id) {
    const numId = Number(id);
    return this.users.find((u) => u.id === numId) || null;
  }

  findByEmail(email) {
    return this.users.find((u) => u.email.toLowerCase() === email.toLowerCase()) || null;
  }

  create({ name, email, age, role = 'user' }) {
    const user = {
      id: this.nextId++,
      name: name.trim(),
      email: email.trim().toLowerCase(),
      age: Number(age),
      role: role || 'user',
      secretNotes: `Личные данные пользователя ${name.trim()}`,
    };
    this.users.push(user);
    const { secretNotes, ...publicUser } = user;
    return publicUser;
  }

  update(id, fields) {
    const user = this.findById(id);
    if (!user) return null;
    if (fields.name !== undefined) user.name = fields.name.trim();
    if (fields.email !== undefined) user.email = fields.email.trim().toLowerCase();
    if (fields.age !== undefined) user.age = Number(fields.age);
    if (fields.role !== undefined) user.role = fields.role;
    const { secretNotes, ...publicUser } = user;
    return publicUser;
  }

  delete(id) {
    const numId = Number(id);
    const index = this.users.findIndex((u) => u.id === numId);
    if (index === -1) return false;
    this.users.splice(index, 1);
    return true;
  }

  authenticate(email, password) {
    const account = MOCK_ACCOUNTS.find(
      (a) => a.email.toLowerCase() === email.toLowerCase() && a.password === password,
    );
    if (!account) return null;
    const user = this.findById(account.userId);
    return {
      token: account.token,
      user: { id: user.id, name: user.name, email: user.email, role: user.role },
    };
  }

  verifyToken(token) {
    const account = MOCK_ACCOUNTS.find((a) => a.token === token);
    if (!account) return null;
    return { id: account.userId, role: account.role, email: account.email };
  }
}

export const db = new MockDatabase();
