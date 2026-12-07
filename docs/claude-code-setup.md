# Claude Code setup for the JimBoost team

Everything below is committed to the repo, so every teammate gets the same setup when they open the project in Claude Code.

## 1. One-time per teammate
1. Install [Claude Code](https://claude.com/claude-code) (CLI, desktop app or the VS Code extension).
2. Open the repo folder. When asked, **trust the folder** and accept the project plugins.
3. (From M0) start the local Docker Postgres.
4. For the GitHub plugin, create a fine-grained GitHub token (repo: issues, pull requests, contents read) and set it as the env var the plugin asks for. Never commit it.
5. For the TypeScript/JS language server plugin: `npm i -g typescript typescript-language-server`.
6. Personal tweaks go in `.claude/settings.local.json` and `CLAUDE.local.md` (both git-ignored).

## 2. Plugins (`.claude/settings.json → enabledPlugins`)
All from the official `claude-plugins-official` marketplace.

| Plugin | Why JimBoost needs it |
|---|---|
| **superpowers** | Disciplined workflow: brainstorm → write plan → TDD → verify before "done". Great for engine work (plan builder, substitution, reliability). |
| **feature-dev** | `/feature-dev` guided feature flow with code-explorer / architect / reviewer agents. |
| **code-review** | `/code-review` on a PR before merging. |
| **pr-review-toolkit** | Specialist PR reviewers (silent failures, test coverage, type design, comments). |
| **security-guidance** | Warns on risky patterns while editing — important with JWT, bcrypt and medical data. |
| **frontend-design** | Distinctive, non-template UI for the trainee app and manager dashboard. |
| **playwright** | Browser automation MCP: Claude can click through the PWA, test RTL/mobile, and write E2E tests. |
| **context7** | Up-to-date docs for React, Express 5, Socket.io, pg, Vite PWA — fewer hallucinated APIs. Authorize once via `/mcp`. |
| **github** | Issues, PRs and project board from inside Claude. |
| **commit-commands** | `/commit`, `/commit-push-pr` with Conventional Commits. |
| **claude-md-management** | Keeps `CLAUDE.md` accurate as the project evolves. |
| **typescript-lsp** | Go-to-definition / diagnostics for JS & TS files. |

## 3. MCP servers
| Server | Use |
|---|---|
| Playwright *(via plugin)* | E2E and visual checks of the PWA on mobile viewport. |
| Context7 *(via plugin)* | Library docs. |
| GitHub *(via plugin)* | Issues / PRs. |

**Database MCP — added in M0, not now.** We want Claude to have read-only access to the local dev DB. When the DB exists, add it to `.mcp.json` with these rules:
- Use a **maintained** server that enforces read-only mode itself, for example Postgres MCP Pro with `--access-mode=restricted`. Do **not** use `@modelcontextprotocol/server-postgres`, which is archived and unmaintained.
- **Pin an exact version** (or image tag). Never use `@latest` or an unpinned `npx -y`.
- Connect as `jimboost_ro` (see `docs/design/schema-draft.sql`). It is read-only at the database level and cannot see `users.password_hash` or `health_questionnaires`.
- Do not auto-allow its query tool in `.claude/settings.json`.

Optional later: **Render** and **Vercel** MCP servers for deploy status/logs, and **Sentry** for production errors.

## 4. Project agents (`.claude/agents/`)
| Agent | When |
|---|---|
| `medical-safety-reviewer` | After any change to rules, questionnaire, plan builder, substitution or rule seeds. |
| `tenant-isolation-auditor` | After any change to routes, SQL, middleware or sockets. |
| `test-data-generator` | Need a sample gym, synthetic trainees with medical profiles, or simulated (incl. false) reports. |
| `fitness-research-assistant` | Finding ACSM / PAR-Q+ / meta-analysis sources and drafting rules. |

Ask for them by name: *"run the tenant-isolation-auditor on my branch"*.

## 5. Project skills (`.claude/skills/`)
| Skill | When |
|---|---|
| `add-api-endpoint` | New/changed REST endpoint. |
| `add-medical-rule` | New rule or training guideline (source required). |
| `add-realtime-event` | New Socket.io event. |
| `seed-exercises` | Import free-exercise-db and tag movement patterns. |
| `design-review` | Before an M/L feature (technical design doc), and after UI work (mobile + RTL screenshots). |
| `ready-for-pr` | Definition of Done gate before every PR: tests, S/M/L size, matching reviews, PR description. |

## 6. Workflow per feature
See [workflow.md](workflow.md): issue → `design-review` (M/L) → feature branch → test-first code → `ready-for-pr` → PR → CI + review → squash-merge.
