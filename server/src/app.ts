import express from "express";
import dotenv from "dotenv";
import { healthCheckController } from "./controllers/health.controller.ts";

dotenv.config();

const app = express();

app.use(express.json());

app.get("/health", healthCheckController);

export default app;
