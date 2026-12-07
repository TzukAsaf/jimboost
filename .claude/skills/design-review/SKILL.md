---
name: design-review
description: Use before implementing any M/L feature in JimBoost (new engine, table, endpoint group, real-time event, or > 150 lines), to write and review a short technical design; and after UI work, to review screens on mobile and RTL. Triggers - "design review", "review my design", "plan this feature", "review the UI".
---

# Design review

Two modes. Pick by what the user asks for: **technical** (before code) or **UI** (after UI code exists).

## Technical design review (before coding)

1. Read `CLAUDE.md`, `docs/architecture.md`, `docs/data-model.md` and the linked issue.
2. If the idea is still fuzzy, use `superpowers:brainstorming` first. For deep codebase analysis use the `feature-dev:code-architect` agent.
3. Write `docs/design/features/<issue-number>-<slug>.md`, one or two pages at most:
   - **Problem & user story** (trainee / manager)
   - **Approach**, plus 1–2 alternatives you rejected and why
   - **Data model changes** (tables/columns, `gym_id` scoping)
   - **API** (method, path, role, request/response)
   - **Real-time events** (name, room, payload)
   - **Engine logic** as pure functions, with inputs and outputs
   - **Safety & tenancy**: how the `CLAUDE.md` invariants still hold
   - **Test plan**: unit, integration, cross-tenant, medical edge cases
   - **Size estimate** (S/M/L) and how to split it if it is L
4. Self-check the design against the invariants in `CLAUDE.md`. If it touches rules, the plan builder or substitution, run the `medical-safety-reviewer` agent on the design. If it touches routes or sockets, run `tenant-isolation-auditor` on it.
5. Open a PR with only the design doc (`docs/design-<slug>` branch) and ask a teammate to approve it. Code starts after approval.

## UI review (after implementing screens)

1. Start the app locally.
2. Use the Playwright MCP to open each changed screen at **375×812 (mobile)** and **1280×800 (manager portal)**, and take screenshots.
3. Check:
   - RTL: layout mirrored, icons and arrows flipped where needed, numbers and units readable
   - touch targets ≥ 44px; the main action reachable with one thumb
   - loading, empty and error states exist
   - real-time updates show up without a refresh (e.g. a machine turning broken)
   - medical adaptations show the "not medical advice" disclaimer
   - contrast and focus states (basic accessibility)
4. Use the `frontend-design` skill for concrete improvement suggestions.
5. Attach the screenshots to the PR.
