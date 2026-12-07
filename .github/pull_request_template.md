## What & why
<!-- Short description. Closes #... -->

## Size & review level
<!-- From the ready-for-pr skill: S / M / L, lines changed, sensitive paths touched -->
- Level: S / M / L
- Design doc (L only): docs/design/features/...

## Evidence
- [ ] `npm run check` passes locally (paste the summary line)
- [ ] CI green
- [ ] `/code-review` run at the right level; findings fixed or explained
- [ ] Project agents run where relevant (`medical-safety-reviewer`, `tenant-isolation-auditor`)
- [ ] UI changes: screenshots at mobile + desktop, RTL checked

## Invariants
- [ ] Tenant data filtered by `gym_id` from the JWT (never from the request)
- [ ] Equipment status changed **only** by managers
- [ ] New medical/training rules have a `source_id` (links below)
- [ ] Medical adaptations show the "not medical advice" disclaimer
