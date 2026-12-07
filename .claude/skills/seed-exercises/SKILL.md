---
name: seed-exercises
description: Use when importing or re-importing the free-exercise-db JSON into the exercises table, or when tagging movement patterns on exercises.
---

# Seed exercises from free-exercise-db

1. Download `dist/exercises.json` from https://github.com/yuhonas/free-exercise-db into `server/src/db/seeds/data/` (git-ignored). Check the license note in that repo before redistributing.
2. Write/extend `server/src/db/seeds/importExercises.js`:
   - map `id → external_id`, `name`, `primaryMuscles[0] → primary_muscle`, `secondaryMuscles → secondary_muscles`, `equipment → equipment_type`, `level → difficulty`
   - upsert with `ON CONFLICT (external_id) DO UPDATE` so re-running is safe
3. **Movement-pattern tagging**: derive `movement_pattern` with a small, reviewed mapping (e.g. `horizontal_push`, `vertical_push`, `horizontal_pull`, `vertical_pull`, `squat`, `hinge`, `lunge`, `carry`, `rotation`, `isolation_<muscle>`). Keep the mapping in `seeds/movementPatterns.js` with tests; log exercises left untagged for manual review.
4. Verify with the `jimboost-db` MCP: counts per primary muscle, per equipment type, and untagged rows.
5. Medical rules that target a movement pattern depend on this tagging — run the `medical-safety-reviewer` agent after changing it.
