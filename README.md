# Prisma ORM v7 release migrations on Gregale

This Node.js Docker sample separates the pooled runtime `DATABASE_URL` from
the direct, release-only `MIGRATION_DATABASE_URL`. Do not point it at a
production database: the initial migration inserts a synthetic note.

1. Create a disposable managed PostgreSQL database and reserve a fresh app
   with `gregale deploy --path . --name YOUR_TEST_APP --create-only`.
2. Attach the database twice: `--env DATABASE_URL --access read_write` and
   `--env MIGRATION_DATABASE_URL --access migration`.
3. Deploy this directory. Verify `/notes` on the exact deployment with
   `gregale release verify DEPLOYMENT_UUID --app YOUR_TEST_APP --path /notes`.
4. Optionally run `bash prepare-drill.sh ../drill-fixtures`. On the disposable
   app only, deploy `../drill-fixtures/valid`, then
   `../drill-fixtures/intentional-failure`. The valid source adds a column and
   returns `revision: "migrated"`. The failing source must not receive traffic.
   Compare the last good revision and application response after it fails.
   A failed database migration may leave metadata that blocks later migrations.
   Discard the disposable database after testing.
