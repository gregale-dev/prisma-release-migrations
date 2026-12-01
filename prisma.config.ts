import { defineConfig } from "prisma/config";

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: { path: "prisma/migrations" },
  // No DATABASE_URL fallback. Generate does not need a database connection.
  datasource: { url: process.env.MIGRATION_DATABASE_URL },
});
