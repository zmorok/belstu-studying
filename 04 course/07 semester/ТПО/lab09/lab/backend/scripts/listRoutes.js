import { createApp } from '../src/app.js';

export function getRoutes(router) {
  const routes = [];
  for (const layer of router.stack) {
    if (layer.route) {
      const path = `/api${layer.route.path}`;
      for (const method of Object.keys(layer.route.methods)) {
        if (layer.route.methods[method]) {
          routes.push({ method: method.toUpperCase(), path });
        }
      }
    }
  }
  return routes.sort((a, b) => a.path.localeCompare(b.path) || a.method.localeCompare(b.method));
}

const { apiRouter } = createApp();
const routes = getRoutes(apiRouter);

console.log('\nДоступные маршруты API:');
console.table(routes);
console.log(`Всего методов: ${routes.length}\n`);
