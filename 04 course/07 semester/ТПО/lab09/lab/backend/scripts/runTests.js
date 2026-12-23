import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));

const result = spawnSync(
  process.execPath,
  ['--test', 'test/method.test.js', 'test/integration.test.js'],
  { cwd: root, stdio: 'inherit' }
);

process.exitCode = result.status ?? 0;
