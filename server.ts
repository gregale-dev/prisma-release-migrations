import { createServer } from "node:http";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/prisma/client.ts";

const url = process.env.DATABASE_URL;
if (!url) throw new Error("DATABASE_URL is required");
if ("MIGRATION_DATABASE_URL" in process.env) throw new Error("Migration credential must not be present at runtime");

const prisma = new PrismaClient({ adapter: new PrismaPg({ connectionString: url, max: 2, connectionTimeoutMillis: 5000 }) });
const revision = "baseline";

createServer(async (req, res) => {
  const send = (status: number, data: unknown) =>
    res.writeHead(status, { "Content-Type": "application/json", "Cache-Control": "no-store" }).end(JSON.stringify(data));

  if (req.method !== "GET") return send(405, { error: "Method not allowed" });
  if (req.url === "/") return send(200, { service: "prisma-release-example" });
  if (req.url !== "/ready" && req.url !== "/notes") return send(404, { error: "Not found" });

  try {
    const notes = await prisma.note.findMany({ orderBy: { id: "asc" }, take: 10 });
    if (req.url === "/ready") return send(200, { ready: true });
    return send(200, { revision, notes });
  } catch {
    return send(503, { error: "Database unavailable" });
  }
}).listen(Number(process.env.PORT || 8080), "0.0.0.0");
