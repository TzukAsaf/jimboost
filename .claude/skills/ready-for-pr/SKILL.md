---
name: ready-for-pr
description: Use when a JimBoost feature or fix is finished and before opening or updating a pull request. Runs the Definition of Done gate - tests, PR size and risk classification (S/M/L), the matching code reviews and project agents - and drafts the PR description. Triggers - "ready for PR", "finish this feature", "open a PR", "is this done".
---

# Ready for PR — the Definition of Done gate

Follow `docs/workflow.md` §2. Do not skip steps, and do not say "done" without evidence.

1. **Branch check.** Not on `main`. Branch is up to date with `origin/main` (`git fetch && git rebase origin/main` or merge). Working tree is committed.
2. **Tests.** Run `npm run check` (or `npm test` before M0 adds `check`). If anything fails, stop and fix it, using `superpowers:systematic-debugging` for anything that isn't obvious. Paste the summary line as evidence.
3. **Size & risk.**
   - `git diff --stat origin/main...HEAD -- . ':!**/package-lock.json' ':!**/tests/**' ':!**/*.test.*' ':!docs/**' ':!**/seeds/data/**'` → total lines changed.
   - Sensitive if the diff touches `server/src/engines/`, `server/src/middleware/`, `server/src/realtime/`, auth routes, schema/migrations or rule seeds.
   - Level: **S** < 150 lines and not sensitive · **M** 150–500 lines or sensitive · **L** > 500 lines, or a new engine/table/real-time event.
   - If **L**: check that an approved design doc exists in `docs/design/features/`. If it does not, say so. Suggest how to split the PR.
4. **Reviews by level.**
   - S: `/code-review low`
   - M: `/code-review medium`, plus the project agents for the touched areas (`medical-safety-reviewer`, `tenant-isolation-auditor`), plus the `design-review` skill in UI mode if there are UI changes
   - L: `/code-review high`, plus everything in M, plus the `pr-review-toolkit` reviewers (silent failures, test coverage)
   - Fix real findings; for false positives, say why. Re-run tests after the fixes.
5. **PR description.** Fill `.github/pull_request_template.md`: what & why, `Closes #<issue>`, size level, reviews run and their outcome, test evidence, screenshots. If the PR adds rules, include the source links.
6. **Open or update the PR** (`gh pr create --fill-first` or `/commit-push-pr`). Request reviewers: 1 for S/M, 2 for L. Never merge it yourself unless a teammate approved and CI is green.
