import express from 'express';
import { db } from './mock-db.js';

export function createApp() {
  const app = express();
  const apiRouter = express.Router();

  app.use(express.json());
  app.use((err, req, res, next) => {
    if (err instanceof SyntaxError && err.status === 400 && 'body' in err) {
      return res
        .status(400)
        .json({
          error: {
            code: 'INVALID_JSON',
            message: 'Некорректный синтаксис JSON в теле запроса',
            details: [{ field: 'body', message: err.message }],
          },
        });
    }
    next(err);
  });

  function extractAuth(req) {
    const authHeader = req.headers['authorization'];
    if (!authHeader) return null;
    const parts = authHeader.split(' ');
    if (parts.length !== 2 || parts[0] !== 'Bearer') return null;
    return db.verifyToken(parts[1]);
  }

  // ROUTES
  // хеалтх
  apiRouter.get('/health', (req, res) => {
    res.json({ status: 'ok', uptime: process.uptime() });
  });

  // авторизация
  apiRouter.post('/auth/login', (req, res) => {
    const { email, password } = req.body || {};
    if (!email || !password) {
      return res
        .status(400)
        .json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Поля email и password обязательны для входа',
            details: [
              ...(!email ? [{ field: 'email', message: 'Email обязателен' }] : []),
              ...(!password ? [{ field: 'password', message: 'Пароль обязателен' }] : []),
            ],
          },
        });
    }
    const result = db.authenticate(email, password);
    if (!result) {
      return res
        .status(401)
        .json({
          error: { code: 'INVALID_CREDENTIALS', message: 'Неверный email или пароль', details: [] },
        });
    }
    res.json(result);
  });

  // пагинация
  apiRouter.get('/users', (req, res) => {
    const pageRaw = req.query.page ?? '1';
    const limitRaw = req.query.limit ?? '10';

    const page = Number(pageRaw);
    const limit = Number(limitRaw);

    const errors = [];
    if (!Number.isInteger(page) || page < 1) {
      errors.push({
        field: 'query.page',
        message: 'Параметр page должен быть целым числом больше 0',
      });
    }
    if (!Number.isInteger(limit) || limit < 1 || limit > 100) {
      errors.push({
        field: 'query.limit',
        message: 'Параметр limit должен быть целым числом от 1 до 100',
      });
    }

    if (errors.length > 0) {
      return res
        .status(400)
        .json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Некорректные параметры пагинации',
            details: errors,
          },
        });
    }

    const result = db.findAll({ page, limit });
    res.json(result);
  });

  // создать пользователя
  apiRouter.post('/users', (req, res) => {
    const contentType = req.headers['content-type'];
    if (contentType && !contentType.includes('application/json')) {
      return res
        .status(400)
        .json({
          error: {
            code: 'UNSUPPORTED_MEDIA_TYPE',
            message: 'Ожидается заголовок Content-Type: application/json',
            details: [
              { field: 'headers.content-type', message: 'Неподдерживаемый тип содержимого' },
            ],
          },
        });
    }

    const body = req.body;
    if (
      !body ||
      typeof body !== 'object' ||
      Array.isArray(body) ||
      Object.keys(body).length === 0
    ) {
      return res
        .status(400)
        .json({
          error: {
            code: 'EMPTY_BODY',
            message: 'Тело запроса не может быть пустым',
            details: [{ field: 'body', message: 'Ожидается непустой JSON-объект' }],
          },
        });
    }

    const errors = [];

    // валидация имени
    if (body.name === undefined || body.name === null) {
      errors.push({ field: 'name', message: 'Поле name обязательно для заполнения' });
    } else if (typeof body.name !== 'string') {
      errors.push({ field: 'name', message: 'Поле name должно быть строкой' });
    } else {
      const trimmed = body.name.trim();
      if (trimmed.length < 2) {
        errors.push({ field: 'name', message: 'Длина поля name должна быть не менее 2 символов' });
      } else if (trimmed.length > 50) {
        errors.push({ field: 'name', message: 'Длина поля name должна быть не более 50 символов' });
      }
    }

    // валидация почты
    if (body.email === undefined || body.email === null) {
      errors.push({ field: 'email', message: 'Поле email обязательно для заполнения' });
    } else if (typeof body.email !== 'string') {
      errors.push({ field: 'email', message: 'Поле email должно быть строкой' });
    } else {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (!emailRegex.test(body.email.trim())) {
        errors.push({ field: 'email', message: 'Некорректный формат email' });
      }
    }

    // валидация возраста
    if (body.age === undefined || body.age === null) {
      errors.push({ field: 'age', message: 'Поле age обязательно для заполнения' });
    } else if (typeof body.age !== 'number' || Number.isNaN(body.age)) {
      errors.push({ field: 'age', message: 'Поле age должно быть числом' });
    } else if (!Number.isInteger(body.age)) {
      errors.push({ field: 'age', message: 'Поле age должно быть целым числом' });
    } else if (body.age < 1 || body.age > 120) {
      errors.push({ field: 'age', message: 'Значение age должно быть в диапазоне от 1 до 120' });
    }

    // валидация роли
    if (body.role !== undefined && body.role !== null) {
      if (!['user', 'admin'].includes(body.role)) {
        errors.push({
          field: 'role',
          message: 'Поле role может принимать только значения "user" или "admin"',
        });
      }
    }

    if (errors.length > 0) {
      return res
        .status(400)
        .json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Ошибка валидации входных данных',
            details: errors,
          },
        });
    }

    // проверка уникальности почты
    if (db.findByEmail(body.email)) {
      return res
        .status(409)
        .json({
          error: {
            code: 'CONFLICT',
            message: 'Пользователь с таким email уже существует',
            details: [{ field: 'email', message: 'Email уже зарегистрирован' }],
          },
        });
    }

    const created = db.create({
      name: body.name,
      email: body.email,
      age: body.age,
      role: body.role,
    });

    res.status(201).json({ user: created, ...created });
  });

  // получить пользователя по айди
  apiRouter.get('/users/:id', (req, res) => {
    const user = db.findById(req.params.id);
    if (!user) {
      return res
        .status(404)
        .json({
          error: {
            code: 'NOT_FOUND',
            message: 'Пользователь не найден',
            details: [{ field: 'params.id', message: 'Пользователь с указанным ID отсутствует' }],
          },
        });
    }
    const { secretNotes, ...publicUser } = user;
    res.json({ user: publicUser, ...publicUser });
  });

  // обновить пользователя по айди
  apiRouter.put('/users/:id', (req, res) => {
    const user = db.findById(req.params.id);
    if (!user) {
      return res
        .status(404)
        .json({
          error: {
            code: 'NOT_FOUND',
            message: 'Пользователь не найден',
            details: [{ field: 'params.id', message: 'Пользователь с указанным ID отсутствует' }],
          },
        });
    }

    const body = req.body;
    if (!body || typeof body !== 'object' || Array.isArray(body)) {
      return res
        .status(400)
        .json({
          error: {
            code: 'EMPTY_BODY',
            message: 'Некорректное тело запроса для обновления',
            details: [],
          },
        });
    }

    const errors = [];
    if (body.name !== undefined) {
      if (
        typeof body.name !== 'string' ||
        body.name.trim().length < 2 ||
        body.name.trim().length > 50
      ) {
        errors.push({ field: 'name', message: 'Длина поля name должна быть от 2 до 50 символов' });
      }
    }
    if (body.email !== undefined) {
      const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
      if (typeof body.email !== 'string' || !emailRegex.test(body.email.trim())) {
        errors.push({ field: 'email', message: 'Некорректный формат email' });
      } else {
        const existing = db.findByEmail(body.email);
        if (existing && existing.id !== user.id) {
          return res
            .status(409)
            .json({
              error: {
                code: 'CONFLICT',
                message: 'Пользователь с таким email уже существует',
                details: [{ field: 'email', message: 'Email уже занят другим пользователем' }],
              },
            });
        }
      }
    }
    if (body.age !== undefined) {
      if (
        typeof body.age !== 'number' ||
        !Number.isInteger(body.age) ||
        body.age < 1 ||
        body.age > 120
      ) {
        errors.push({ field: 'age', message: 'Значение age должно быть целым числом от 1 до 120' });
      }
    }

    if (errors.length > 0) {
      return res
        .status(400)
        .json({
          error: {
            code: 'VALIDATION_ERROR',
            message: 'Ошибка валидации обновляемых данных',
            details: errors,
          },
        });
    }

    const updated = db.update(user.id, body);
    res.json({ user: updated, ...updated });
  });

  // удалить пользователя по айди
  apiRouter.delete('/users/:id', (req, res) => {
    const user = db.findById(req.params.id);
    if (!user) {
      return res
        .status(404)
        .json({
          error: {
            code: 'NOT_FOUND',
            message: 'Пользователь не найден',
            details: [{ field: 'params.id', message: 'Пользователь с указанным ID отсутствует' }],
          },
        });
    }
    db.delete(user.id);
    res.status(204).end();
  });

  // приватные данные пользователя
  apiRouter.get('/users/:id/private', (req, res) => {
    const auth = extractAuth(req);
    if (!auth) {
      return res
        .status(401)
        .json({
          error: { code: 'UNAUTHORIZED', message: 'Требуется аутентификация', details: [] },
        });
    }

    const targetUser = db.findById(req.params.id);
    if (!targetUser) {
      return res
        .status(404)
        .json({ error: { code: 'NOT_FOUND', message: 'Пользователь не найден', details: [] } });
    }

    if (auth.id !== targetUser.id && auth.role !== 'admin') {
      return res
        .status(403)
        .json({
          error: {
            code: 'FORBIDDEN',
            message: 'Доступ к данным другого пользователя запрещен (изоляция данных)',
            details: [],
          },
        });
    }

    res.json({
      id: targetUser.id,
      name: targetUser.name,
      email: targetUser.email,
      secretNotes: targetUser.secretNotes,
    });
  });

  // эндпоинт администратора
  apiRouter.get('/admin/users', (req, res) => {
    const auth = extractAuth(req);
    if (!auth) {
      return res
        .status(401)
        .json({
          error: { code: 'UNAUTHORIZED', message: 'Требуется аутентификация', details: [] },
        });
    }

    if (auth.role !== 'admin') {
      return res
        .status(403)
        .json({
          error: {
            code: 'FORBIDDEN',
            message: 'Доступ запрещен: требуются права администратора',
            details: [],
          },
        });
    }

    res.json({
      users: db.users,
      totalUsers: db.users.length,
      adminNotice: 'Полный доступ к данным пользователей',
    });
  });

  app.use('/api', apiRouter);
  app.use((req, res) => {
    res
      .status(404)
      .json({
        error: {
          code: 'NOT_FOUND',
          message: `Конечная точка ${req.method} ${req.originalUrl} не найдена`,
          details: [],
        },
      });
  });

  app.use((err, req, res, next) => {
    res
      .status(500)
      .json({
        error: {
          code: 'INTERNAL_ERROR',
          message: err.message || 'Внутренняя ошибка сервера',
          details: [],
        },
      });
  });

  return { app, apiRouter, db };
}
