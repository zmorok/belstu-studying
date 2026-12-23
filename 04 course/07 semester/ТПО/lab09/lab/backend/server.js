import { createApp } from './src/app.js';

const PORT = process.env.PORT || 3000;
const { app } = createApp();

const server = app.listen(PORT, '127.0.0.1', () => {
  console.log(`API сервер запущен: http://127.0.0.1:${PORT}/api`);
});

export default server;
