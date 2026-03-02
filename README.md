# {{PACKAGE_NAME}}

[![CI]({{REPO_URL}}/actions/workflows/ci.yml/badge.svg)]({{REPO_URL}}/actions/workflows/ci.yml)
[![npm version](https://img.shields.io/npm/v/{{PACKAGE_NAME}}.svg)](https://www.npmjs.com/package/{{PACKAGE_NAME}})
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](./LICENSE)

{{DESCRIPTION}}

## Installation

```bash
npm install {{PACKAGE_NAME}}
# or
pnpm add {{PACKAGE_NAME}}
```

## Usage

```ts
import { Hono } from "hono";
import { {{MIDDLEWARE_NAME}} } from "{{PACKAGE_NAME}}";

const app = new Hono();

app.use({{MIDDLEWARE_NAME}}());

app.get("/", (c) => c.text("Hello!"));

export default app;
```

## Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| — | — | — | Define your options here |

## License

[MIT](./LICENSE)

---

> **Note**: This project was bootstrapped from [hono-middleware-template](https://github.com/paveg/hono-middleware-template). CI does not run on the template repository itself — run `scripts/setup.sh` after cloning to initialize the project.
