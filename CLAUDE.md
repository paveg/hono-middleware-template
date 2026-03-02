# CLAUDE.md

## Project

{{DESCRIPTION}}

## Commands

- `pnpm test` — Run tests (vitest)
- `pnpm build` — Build ESM + CJS (tsup)
- `pnpm lint` — Check linting (biome)
- `pnpm lint:fix` — Auto-fix lint issues
- `pnpm format` — Format code
- `pnpm typecheck` — Type check (tsc --noEmit)
- `pnpm release` — Build + changeset publish

## Architecture

- `src/middleware.ts` — Core middleware (`{{MIDDLEWARE_NAME}}`)
- `src/types.ts` — `MiddlewareOptions` type definitions
- `src/index.ts` — Public API re-exports

## Conventions

- Package manager: pnpm (not npm)
- Formatter/linter: Biome (tabs, double quotes, semicolons always, line width 100)
- Pre-commit hook: lefthook runs `biome check` on staged files
- Tests: vitest with v8 coverage (100% coverage target)
- TDD: write tests first, then implementation
- Versioning: changesets (`pnpm changeset`)
- GitHub comments and code comments in English
