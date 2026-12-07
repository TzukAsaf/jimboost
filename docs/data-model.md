# Data model

Draft: [`design/schema-draft.sql`](design/schema-draft.sql) (moves to `server/src/db/schema.sql` in M0).

| Table | Tenant-scoped | Purpose |
|---|---|---|
| `gyms` | — | A gym (tenant) |
| `users` | `gym_id` | Trainees and managers; `role`, bcrypt `password_hash` |
| `equipment` | `gym_id` | Machines in a gym; `status` = `working` / `broken` / `in_repair` — changed by managers only |
| `exercises` | global | Imported from free-exercise-db; muscles, equipment type, difficulty, movement pattern |
| `sources` | global | Research/guideline reference (title, year, url) |
| `medical_rules` | global | condition + action (`block` / `limit_intensity` / `recommend`) + `source_id` |
| `medical_rule_exercises` | global | Which exercises (or movement patterns) a rule applies to |
| `training_guidelines` | global | goal + level → sets, reps, %1RM, rest, weekly volume, frequency + `source_id` |
| `health_questionnaires` | user | PAR-Q+ answers, `red_flag`, `doctor_clearance_at` |
| `plans`, `plan_items` | `gym_id` | Weekly plan; each item has a `reason` |
| `equipment_reports` | `gym_id` | Trainee signals (`broken` / `working`) with `reliability` score; never change status directly |
