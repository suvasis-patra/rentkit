import { betterAuth } from "better-auth";
import { Pool } from "pg";
import { env } from "./env.ts";

export const auth = betterAuth({
  database: new Pool({
    // connection options
    connectionString: env.DATABASE_URL,
  }),
});
