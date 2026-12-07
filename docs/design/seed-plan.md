# Seeds

- `exercises` — one-time import from [free-exercise-db](https://github.com/yuhonas/free-exercise-db) (`dist/exercises.json`). Download into `seeds/data/` (git-ignored) and run the import script (see the `seed-exercises` skill). Then tag `movement_pattern`.
- `sources`, `medical_rules`, `training_guidelines` — hand-entered from PAR-Q+, ACSM guidelines and meta-analyses. Every rule needs a `source_id`.
- Test data — one sample gym, synthetic users with varied medical profiles, simulated reports (incl. false ones). Synthetic only, never real people.
