#!/usr/bin/env bash
set -euo pipefail
source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
output=${1:?"Usage: ./prepare-drill.sh /path/to/new-output-dir"}
if [[ -e "$output" ]]; then
  printf 'Refusing to overwrite %s\n' "$output" >&2
  exit 1
fi
mkdir -p "$output/valid" "$output/intentional-failure"
python3 - "$source_dir" "$output" <<'PY'
from pathlib import Path
from shutil import copy2, copytree
import sys

source, output = map(Path, sys.argv[1:])
valid = output / "valid"
bad = output / "intentional-failure"
for name in ("Dockerfile", ".dockerignore", ".gitignore", "gregale.yaml", "package.json", "package-lock.json", "prisma.config.ts", "server.ts"):
    copy2(source / name, valid / name)
copytree(source / "prisma", valid / "prisma")
schema = valid / "prisma/schema.prisma"
schema.write_text(schema.read_text().replace("  title String\n", "  title String\n  published Boolean @default(false)\n"))
server = valid / "server.ts"
server.write_text(server.read_text().replace('const revision = "baseline"', 'const revision = "migrated"'))
migration = valid / "prisma/migrations/20261201100000_publish_note"
migration.mkdir()
(migration / "migration.sql").write_text('ALTER TABLE "Note" ADD COLUMN "published" BOOLEAN NOT NULL DEFAULT false;\n'
                                      'UPDATE "Note" SET "published" = true WHERE "title" = \'Release migration fixture\';\n')
copytree(valid, bad, dirs_exist_ok=True)
server = bad / "server.ts"
server.write_text(server.read_text().replace('const revision = "migrated"', 'const revision = "must-not-serve"'))
migration = bad / "prisma/migrations/20261201110000_intentional_failure"
migration.mkdir()
(migration / "migration.sql").write_text("-- Disposable database only: a deliberate error with no data changes.\nBEGIN;\nSELECT 1 / 0;\nCOMMIT;\n")
PY
printf 'Prepared valid and intentional-failure fixtures in %s. Use only with an app and database created for the drill.\n' "$output"
