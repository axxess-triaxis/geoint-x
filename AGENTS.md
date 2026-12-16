# AGENTS.md

Guidance for AI coding agents (Claude Code, Codex, Copilot, Cursor and others) working in this repository.

## Purpose

GEOINT-X is geospatial change intelligence for Assam (North-East SEVA FIRST Innovation Challenge 2026): dual-date Sentinel-2 land-use change and encroachment monitoring with scene provenance and human review gates.

## Repository map

- `backend/`: Python package `geointx` (change detection, geo, priority, agent, cases, API) with its own `pyproject.toml`, `uv.lock` and tests
- `frontend/`: Vite + TypeScript app with Playwright e2e
- `scripts/`: demo pack builder and archive, scheduler backtest
- `data/`: demo data
- `docs/`: architecture audit, backtest, data sources, limitations

## Commands

```bash
(cd backend && uv sync && uv run pytest)
(cd backend && uv run ruff check src tests ../scripts && uv run ruff format --check src tests)
(cd backend && uv run mypy src)
(cd frontend && npm ci && npm run typecheck && npm run lint && npm run build)
# e2e needs the demo rasters (see data/README.md) and a Playwright browser
(cd backend && uv run python ../scripts/demo_pack_archive.py fetch)
(cd frontend && npx playwright install chromium && npm run test:e2e)
```

## CI

`ci.yml` runs the backend checks (ruff, mypy, pytest) and the frontend typecheck, lint and build on every pull request and on `main`; CodeQL also runs.

## Rules

- Every scene carries SHA-256 provenance; do not drop or bypass it.
- Change findings go through human review; never auto-publish an enforcement finding.
- Read `docs/LIMITATIONS.md` before claiming accuracy.
- Never commit secrets, tokens or `.env` files; document new variables by name only.
- Keep changes small and focused; match the style of the surrounding code.

## Further reading

- `docs/ARCHITECTURE_AUDIT.md`
- `docs/DATA_SOURCES.md`
- `docs/LIMITATIONS.md`
- `docs/BACKTEST.md`
