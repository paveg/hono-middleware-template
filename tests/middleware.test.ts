import { Hono } from "hono";
import { describe, expect, it } from "vitest";
import { {{MIDDLEWARE_NAME}} } from "../src";

describe("{{MIDDLEWARE_NAME}}", () => {
	it("should call next middleware", async () => {
		const app = new Hono();
		app.use({{MIDDLEWARE_NAME}}());
		app.get("/", (c) => c.text("OK"));

		const res = await app.request("/");
		expect(res.status).toBe(200);
		expect(await res.text()).toBe("OK");
	});
});
