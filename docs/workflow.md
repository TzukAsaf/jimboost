# Development workflow

How a change goes from idea to `main`. Short version:

```
issue → (design review if M/L) → feature branch → code + tests locally → ready-for-pr gate
      → PR → CI green + review(s) → squash-merge → auto-deploy to the demo environment
```

## 1. Branching — GitHub Flow

- `main` is always deployable. Nobody pushes to it directly.
- One short-lived branch per issue, cut from an up-to-date `main`:
  `feat/substitution-ranking`, `fix/report-dedup`, `docs/rules-sources`, `chore/ci-cache`, `test/tenant-isolation`.
- Keep branches small and alive for **≤ 3 days**. Rebase on `main` (or merge `main` in) before asking for review.
- Merge with **squash merge**. The PR title becomes the commit, so write it in Conventional Commits form (`feat: rank substitutes by movement pattern`).
- Delete the branch after merge.

## 2. Definition of Done — scaled by PR size

The `ready-for-pr` skill works out the size and risk for you. Run it before opening a PR.

**Size** = lines changed, not counting tests, lockfiles, seed data and docs.
**Sensitive paths** (always reviewed at least at the M level): `server/src/engines/`, `server/src/middleware/`, `server/src/realtime/`, auth routes, the DB schema and migrations, medical/training rule seeds.

| Level | When | Before coding | Before merge |
|---|---|---|---|
| **S** | < 150 lines, no sensitive path | — | Tests pass locally and in CI · `/code-review` (low) · **1 approval** |
| **M** | 150–500 lines, **or** any sensitive path | Short design note in the issue | S, plus `/code-review` (medium) · the matching project agent(s) · UI screenshots (mobile + RTL) |
| **L** | > 500 lines, **or** a new engine / DB table / real-time event | **Design review** (`design-review` skill) approved by a teammate | M, plus `/code-review` (high) · `pr-review-toolkit` reviewers · **2 approvals** · try to split it first |

Always, at every size:
- New behaviour has tests. Bug fixes come with a test that failed before the fix.
- No `gym_id` from the request, no direct changes to `equipment.status` by trainees, no rule without a source (see `CLAUDE.md`).
- Claude's review **adds to** a human review. It never replaces it.

### Project agents per area
| Touched | Run |
|---|---|
| Rules, questionnaire, plan builder, substitution, rule seeds | `medical-safety-reviewer` |
| Routes, SQL, middleware, sockets | `tenant-isolation-auditor` |
| UI | `design-review` skill in UI mode (Playwright screenshots, mobile + RTL) |

## 3. Local environment (each teammate)

Everyone can run the **same checks as CI** on their own machine before pushing.

| Tool | Version |
|---|---|
| Node.js | 22 LTS (see `.nvmrc`) |
| Docker Desktop | latest, used for PostgreSQL |
| Git + GitHub CLI | latest |
| Claude Code | latest, with the project plugins |

Added in M0:
- `docker-compose.yml` with **two databases**: `jimboost` (dev data) and `jimboost_test` (wiped by the tests), so running tests never destroys your dev data.
- `.env.example` → copy to `.env` (git-ignored). Everyone has their own secrets.
- `npm run check` = lint + unit tests + integration tests + client build, the same command CI runs.
- A pre-push git hook (husky) that runs the fast unit tests.

Working on two things at once? Use `git worktree` (or Claude Code worktrees) instead of stashing.

## 4. CI — GitHub Actions (`.github/workflows/ci.yml`)

Runs on every PR and on every push to `main`:
1. `npm ci`
2. lint
3. unit tests (engines, no DB)
4. integration tests against a PostgreSQL service container
5. client build

The workflow is already in the repo. Until M0 adds `package.json` it reports "no code yet" and passes.

**Required checks on `main`** (branch protection / ruleset):
- PR required, 1 approval (2 for L, by convention), stale approvals dismissed on new pushes
- the `CI` check must pass, and the branch must be up to date with `main`
- no force pushes, no deletions

> Branch protection on a **private** repo needs GitHub Pro / Team. Students get Pro free through the **GitHub Student Developer Pack** (education.github.com). The repo owner should claim it, or the team can make the repo public.

## 5. CD — deployments

| Environment | Trigger | Where |
|---|---|---|
| **Local** | you | your machine + Docker Postgres |
| **PR preview** | every PR | Vercel preview URL for the client (posted on the PR automatically); it talks to the demo API |
| **Demo / staging** | merge to `main` | Vercel (client) + Render (API + Postgres). Set Render auto-deploy to **"after CI checks pass"** |
| **Milestone release** | git tag `v0.1`, `v0.2`, … | the same demo environment. The tag marks what you presented and gets GitHub release notes |

- DB migrations (a tool such as `node-pg-migrate`, chosen in M0) run as Render's **pre-deploy command**, so the schema changes before the new code starts.
- Secrets live only in GitHub / Render / Vercel settings, never in the repo.
- Demo data is synthetic. The demo DB is reset from seeds before each presentation.

## 6. Optional: automatic Claude review on every PR
The Claude Code GitHub Action can post a review on every PR. It needs an Anthropic API key stored as a repo secret, and it costs money per run. It is worth turning on once PR volume grows. Until then, each author runs `/code-review` locally through `ready-for-pr`.
