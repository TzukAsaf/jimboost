# Roadmap & suggested task split (5 people)

Each milestone ends with a demo. Tasks become GitHub issues on the project board.

## M0 — Foundations (week 1–2)
- Code scaffold (client + server), CI, Docker Postgres, schema v1 from `docs/design/schema-draft.sql`, read-only DB MCP server (see `docs/claude-code-setup.md` §3), seed `free-exercise-db` *(DB owner)*
- Auth: register/login, JWT, roles, tenant middleware *(backend)*
- Client shell: routing, RTL, PWA manifest, login screens *(frontend)*
- Source & rule collection: PAR-Q+, ACSM — first 15 rules with sources *(research owner)*

## M1 — Core plan (week 3–5)
- Health questionnaire + red-flag flow + doctor clearance
- `medicalRules` engine + tests
- `planBuilder` engine + weekly plan UI with "why this exercise"
- Manager: equipment inventory CRUD

## M2 — Real time (week 6–8)
- Socket.io rooms per gym; manager status changes broadcast
- `substitution` engine + "machine broken → alternative" UI
- Trainee fault reporting and "still broken?" prompt

## M3 — Community & polish (week 9–11)
- `reliability` engine, calibrated with simulated (incl. false) reports
- Manager real-time dashboard with reliability scores
- E2E tests (Playwright), accessibility, mobile polish
- Plan review with a certified trainer

## M4 — Ship (week 12)
- Deploy: Render (API + Postgres) and Vercel (client)
- Final docs, demo script, presentation

## Suggested ownership
| Area | Owner |
|---|---|
| DB, seeds, data model | _TBD_ |
| Auth, tenancy, API | _TBD_ |
| Engines (plan / substitution / rules / reliability) | _TBD_ |
| Trainee app (mobile) | _TBD_ |
| Manager portal + real time | _TBD_ |
