import { Response } from "express";

interface IApiResponseOptions<T> {
  statusCode: number;
  message: string;
  data?: T;
}

export function sendResponse<T>(
  res: Response,
  responseOptions: IApiResponseOptions<T>,
) {
  const { statusCode, message, data } = responseOptions;
  return res.status(statusCode).json({ success: true, message, data });
}
