# JimBoost — project rules for Claude

Smart personal-trainer app: gym-aware plans, research-based medical rules, real-time equipment substitution, Waze-style community verification. Full-stack JavaScript monorepo (`client/` React PWA, `server/` Express + PostgreSQL + Socket.io). Read `docs/architecture.md` and `docs/data-model.md` before larger changes.

## Non-negotiable domain rules

1. **Tenant isolation.** Every query on tenant data filters by `gym_id`, taken from the authenticated user (`req.user.gymId`), never from the request body or query string. Socket.io events go to the room `gym:<gymId>` only.
2. **Only a manager changes equipment status.** Trainee reports (`equipment_reports`) are *signals* with a reliability score; they never update `equipment.status` directly. Enforce with `requireRole('manager')`.
3. **Every medical or training rule cites a source.** `medical_rules.source_id` and `training_guidelines.source_id` are `NOT NULL`. Never invent a rule or a number without a real reference (ACSM, PAR-Q+, peer-reviewed meta-analysis). If unsure, leave a TODO and ask — do not guess.
4. **Red flag → no plan.** If the health questionnaire raises a red flag, the plan builder refuses until `doctor_clearance` is recorded.
5. **Substitution order is fixed:** (a) drop medically blocked exercises → (b) drop exercises needing broken equipment → (c) rank the rest by similarity: primary muscle > secondary muscles > movement pattern > difficulty.
6. **Explain choices.** Every plan item stores a human-readable `reason`.
7. **Not medical advice.** Any UI that shows medical adaptations shows the disclaimer.

## Code conventions

- ES modules (`"type": "module"`), Node 20+. Async/await, no callbacks.
- SQL: parameterized queries only (`$1, $2`), never string concatenation.
- Validate request bodies at the route boundary; return `{ error: { code, message } }` on failure.
- Engines (`server/src/engines/*`) are **pure functions** (data in, decision out, no DB/IO) so they are easy to unit-test. Routes load data, call engines, persist results.
- Tests: `node --test` + `supertest` in `server/tests`. Every engine change needs a unit test; every new endpoint needs a tenant-isolation test (user of gym A cannot see/modify gym B).
- Client: functional components + hooks; mobile-first for trainee screens; Hebrew UI is RTL (`dir="rtl"`).
- Commits: Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `refactor:`).

## Definition of Done (see `docs/workflow.md`)

- Never commit to `main`. One feature branch per issue, PR into `main`, squash-merge.
- M/L features (> 150 lines, sensitive paths, a new engine/table/event) start with the `design-review` skill.
- Every change ends with the `ready-for-pr` skill: tests pass locally, size level S/M/L, `/code-review` at the matching level, project agents for the touched areas. Never claim done without test output as evidence.

## Current phase

Design only — **do not write application code unless the team explicitly asks.** Work on docs, the schema draft (`docs/design/schema-draft.sql`), issues and plans. When M0 starts, add a Commands section here (dev, test, db init).

## Shared Claude tooling

Use the project agents in `.claude/agents/` (run `medical-safety-reviewer` on any change to rules/plan/substitution code, `tenant-isolation-auditor` on any route, query or socket change) and the skills in `.claude/skills/` for recurring tasks.
