# JimBoost

**A personal-trainer app that knows your gym.** JimBoost builds a training plan from the equipment that actually works in *your* gym, adapts it to your health profile using research-backed rules, swaps exercises in real time when a machine breaks, and lets the community verify equipment status Waze-style.

> JimBoost adapts training to limitations the user reports. It is **not** medical advice and does not replace a doctor.

## The four pillars

| # | Pillar | What it does |
|---|--------|--------------|
| 1 | **Gym-aware plans** | Plans use only equipment the gym manager marked as working. |
| 2 | **Research-based medical rules** | Health questionnaire (PAR-Q+) + rules engine that blocks exercises, caps intensity and recommends strengthening. Every rule stores its research source. |
| 3 | **Real-time substitution** | Broken machine → instant alternative for the same muscle group. Only the manager changes a machine's status. |
| 4 | **Community verification** | Trainees confirm "still broken?" with one tap; each report gets a reliability score that helps (never replaces) the manager's decision. |

## Stack

| Layer | Tech |
|-------|------|
| Client (trainee mobile app + manager portal) | React, Vite, PWA |
| Server | Node.js, Express (REST API) |
| Database | PostgreSQL (multi-tenant: every row is scoped by `gym_id`) |
| Real-time | Socket.io (one room per gym) |
| Auth | JWT + bcrypt, role-based (`trainee`, `manager`) |
| Deploy | Render (server), Vercel (client) |

## Status

**Design phase — no application code yet.** This repo holds the design, the data-model draft, the roadmap and the shared Claude Code setup. Implementation starts at milestone M0 in the [roadmap](docs/roadmap.md).

## Repository layout

```
docs/              proposal, architecture, data model, roadmap, Claude Code setup
docs/design/       schema draft (SQL) and seed-data plan
.claude/           shared Claude Code agents, skills and settings for the team
.github/           PR and issue templates
```

Planned code layout (created in M0): `client/` (React PWA) and `server/` (Express with `src/engines`, `src/routes`, `src/realtime`, `src/db`).

## Working with Claude Code

This repo is pre-configured for Claude Code. See **[docs/claude-code-setup.md](docs/claude-code-setup.md)** for the plugins, MCP servers, agents and skills the team uses, and **[CLAUDE.md](CLAUDE.md)** for the project rules Claude follows.

## Docs

- [Project proposal (summary)](docs/proposal.md)
- [Architecture](docs/architecture.md)
- [Data model](docs/data-model.md)
- [Roadmap & task split](docs/roadmap.md)
- [Development workflow: branches, Definition of Done, CI/CD](docs/workflow.md)
- [Contributing](CONTRIBUTING.md)
