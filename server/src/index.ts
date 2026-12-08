import app from "./app.ts";
import { env } from "./utils/env.ts";
import { pool } from "./utils/pool.ts";

async function startServer() {
  const server = app.listen(env.PORT, () =>
    console.log(`Server started on ${env.PORT} port`),
  );

  async function shutdown() {
    console.log("Shutting down server...");

    server.close(async (error) => {
      if (error) {
        console.error("Error closing HTTP server:", error);
        process.exitCode = 1;
      }

      try {
        await pool.end();
        console.log("PostgreSQL pool closed.");
      } catch (error) {
        console.error("Error closing PostgreSQL pool:", error);
        process.exitCode = 1;
      }
    });
  }

  process.on("SIGINT", shutdown);
  process.on("SIGTERM", shutdown);
}

startServer();
