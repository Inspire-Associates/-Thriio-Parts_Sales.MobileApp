# admin-web
React + TypeScript + Vite admin portal. See docs/architecture (Clean Architecture and Folder Standards).

- Run: pnpm install, then pnpm dev (copy .env.example to .env)
- Test: pnpm test. Typecheck: pnpm typecheck. Lint: pnpm lint
- Layers per feature: domain/ (pure TS) <- data/ (api, mapper, queries) <- ui/
- Roles: edit src/app/access.ts only. The API must enforce the same rules.
- A feature imports another feature only through its index.ts.
