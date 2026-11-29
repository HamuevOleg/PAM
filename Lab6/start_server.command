#!/bin/zsh
set -eu
export PATH="$HOME/.local/bin:$PATH"
cd "${0:A:h}/../Lab2/server"
if ! command -v node >/dev/null || ! node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 24 ? 0 : 1)'; then
  echo 'Node.js 24 or newer is required.'
  read 'answer?Press Enter to close.'
  exit 1
fi
if [[ ! -f node_modules/tsx/dist/cli.mjs ]]; then
  if ! command -v pnpm >/dev/null; then
    echo 'Install pnpm 11.25.0 and run pnpm install --frozen-lockfile in Lab2/server.'
    read 'answer?Press Enter to close.'
    exit 1
  fi
  pnpm install --frozen-lockfile
fi
exec node node_modules/tsx/dist/cli.mjs src/index.ts
