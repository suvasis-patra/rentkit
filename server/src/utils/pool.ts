import { Pool } from "pg";
import { env } from "./env.ts";

export const pool = new Pool({
  connectionString: env.DATABASE_URL,
  // Neon connections require SSL.
  ssl: {
    rejectUnauthorized: false,
  },
  // Maximum number of simultaneous connections.
  max: 10,
  // Close idle connections after 30 seconds.
  idleTimeoutMillis: 30_000,
  // Wait up to 5 seconds for a connection.
  connectionTimeoutMillis: 5_000,
});

// Handle unexpected errors on idle clients.
pool.on("error", (error) => {
  console.error("Unexpected PostgreSQL pool error:", error);
});
