import type { ErrorRequestHandler, RequestHandler } from 'express';

// Throw this when we know what went wrong. The message is shown to the member.
export class HttpError extends Error {
  readonly status: number;

  constructor(status: number, message: string, options?: ErrorOptions) {
    super(message, options);
    this.status = status;
  }
}

// Runs when no route matched the request.
export const notFound: RequestHandler = (req, res) => {
  res.status(404).json({ error: 'Not found' });
};

// Runs when a route throws. Express recognises it by its four parameters.
export const handleError: ErrorRequestHandler = (
  error: unknown,
  req,
  res,
  next,
) => {
  // Part of the reply is already sent, so Express can only close the connection.
  if (res.headersSent) {
    next(error);
    return;
  }

  if (error instanceof HttpError) {
    res.status(error.status).json({ error: error.message });
    return;
  }

  // Express itself rejects some requests, such as a badly encoded address.
  if (error instanceof Error && 'status' in error && error.status === 400) {
    res.status(400).json({ error: 'Bad request' });
    return;
  }

  // Anything else is a bug. Log the details, but don't show them to visitors.
  console.error(error);
  res.status(500).json({ error: 'Something went wrong' });
};
