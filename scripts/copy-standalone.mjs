// Copies build output into the standalone server bundle (cross-platform
// replacement for `cp -r` so `npm run build` works on Windows).
import { cpSync, existsSync, rmSync } from 'node:fs'
import { join } from 'node:path'

const root = process.cwd()
const standalone = join(root, '.next', 'standalone')
const nextStandalone = join(standalone, '.next')

if (!existsSync(nextStandalone)) {
  console.error('Standalone build not found — run `next build` first.')
  process.exit(1)
}

// .next/static → .next/standalone/.next/static
rmSync(join(nextStandalone, 'static'), { recursive: true, force: true })
cpSync(join(root, '.next', 'static'), join(nextStandalone, 'static'), { recursive: true })
console.log('✓ copied .next/static')

// public → .next/standalone/public
rmSync(join(standalone, 'public'), { recursive: true, force: true })
cpSync(join(root, 'public'), join(standalone, 'public'), { recursive: true })
console.log('✓ copied public')
