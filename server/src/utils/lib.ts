import { query } from "./query.ts";

export async function checkDatabaseConnection() {
  await query("SELECT 1");
}
