import { createMiddleware } from "hono/factory";
import type { MiddlewareOptions } from "./types";

export function {{MIDDLEWARE_NAME}}(options: MiddlewareOptions = {}) {
	return createMiddleware(async (c, next) => {
		await next();
	});
}
