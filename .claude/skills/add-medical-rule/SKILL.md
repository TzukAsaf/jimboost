---
name: add-medical-rule
description: Use when adding or changing a medical rule (block / limit_intensity / recommend) or a training guideline (sets, reps, %1RM, rest, volume). Enforces a real research source and tests.
---

# Add a medical or training rule

A rule without a verifiable source is not allowed in JimBoost.

1. **Source first.** Use the `fitness-research-assistant` agent (or do the research yourself) to find a PAR-Q+, ACSM, or peer-reviewed meta-analysis source. Record title, year, URL and the supporting claim. If you cannot verify one, stop and open a `medical-rule` issue instead.
2. **Seed rows** in `server/src/db/seeds/rules.sql` (or the JSON seed the team uses):
   - `sources` row
   - `medical_rules` row: `condition`, `action`, `params` (JSON), `rationale`, `source_id`
   - `medical_rule_exercises` rows: specific `exercise_id`s and/or a `movement_pattern`
   - or a `training_guidelines` row with `source_id`
3. **Engine** (`server/src/engines/medicalRules.js`): if the action type or params are new, extend the pure function and keep the output shape `{ redFlag, blockedExerciseIds, intensityCaps, recommendations }`.
4. **Tests**: a synthetic user with the condition — assert the exercise is blocked/capped in the plan builder **and** never returned by substitution.
5. Run `npm test -w server`, then the `medical-safety-reviewer` agent. Put the source link in the PR description.
