# Repository Guidelines

## Project Structure & Module Organization
- Keep a simple, predictable layout. Place production code in `src/` (language-specific subfolders welcome), tests in `tests/`, and developer docs in `docs/`. Assets (fixtures, sample data) belong under `assets/` or `tests/fixtures/`.
- Co-locate lightweight helpers with their feature when it improves clarity; otherwise use shared utilities in `src/lib/`.
- Add a short `README.md` inside new directories to explain intent when structure is non-obvious.

## Build, Test, and Development Commands
- Prefer `make` targets to wrap setup, lint, build, and test flows. Suggested pattern:
  - `make install` — install dependencies.
  - `make lint` — run linters/formatters.
  - `make test` — execute automated tests.
  - `make dev` — start the local dev server or watcher.
- If you add a `package.json` or similar toolchain, mirror these commands as scripts (e.g., `npm run lint`, `npm test`, `npm run dev`) and keep them documented here.

## Coding Style & Naming Conventions
- Use 4-space indented C++
- 4-space for Python. Keep line length near 100 characters.

## Testing Guidelines
- Add fast, isolated unit tests alongside integration tests in `tests/`. Favor deterministic fixtures over network calls.
- Name test files with `.test` or `.spec` suffixes and ensure each new feature ships with accompanying tests.

## Commit & Pull Request Guidelines
- Follow Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, etc.) to keep history scannable.
- Each PR should: describe the change, note any breaking behaviors, reference related issues, and include before/after details (logs, screenshots, or CLI output when relevant).
- Keep commits small and focused; prefer rebasing over merging to maintain a linear history.

## Security & Configuration Tips
- Commit only non-secret configuration. Use `.env.example` to document required variables; never commit real credentials.
- Add `.gitignore` entries for build artifacts, virtual envs, and editor files before pushing.
