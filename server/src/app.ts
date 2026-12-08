import express from "express";
import dotenv from "dotenv";
import { healthCheckController } from "./controllers/health.controller.ts";
import { notFoundMiddleware } from "./middlewares/not-found.middleware.ts";
import { errorMiddleware } from "./middlewares/error.middleware.ts";

dotenv.config();

const app = express();

app.use(express.json());

app.get("/health", healthCheckController);

app.use(notFoundMiddleware);
app.use(errorMiddleware);

export default app;
