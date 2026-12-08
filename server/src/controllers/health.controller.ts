import { Request, Response } from "express";
import { checkDatabaseConnection } from "../utils/lib.ts";

export async function healthCheckController(_req: Request, res: Response) {
  try {
    await checkDatabaseConnection();

    res.status(200).json({
      status: "ok",
      database: "connected",
    });
  } catch (error) {
    console.error("Database health check failed:", error);

    res.status(503).json({
      status: "error",
      database: "disconnected",
    });
  }
}
