-- JimBoost schema v1. Tenant tables carry gym_id; always filter by it.

CREATE TABLE IF NOT EXISTS gyms (
  id          SERIAL PRIMARY KEY,
  name        TEXT NOT NULL,
  city        TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
  id             SERIAL PRIMARY KEY,
  gym_id         INT NOT NULL REFERENCES gyms(id),
  email          TEXT NOT NULL UNIQUE,
  password_hash  TEXT NOT NULL,
  display_name   TEXT NOT NULL,
  role           TEXT NOT NULL CHECK (role IN ('trainee', 'manager')),
  goal           TEXT CHECK (goal IN ('strength', 'hypertrophy', 'endurance', 'weight_loss', 'general_fitness')),
  level          TEXT CHECK (level IN ('beginner', 'intermediate', 'expert')),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS users_gym_idx ON users(gym_id);

CREATE TABLE IF NOT EXISTS sources (
  id     SERIAL PRIMARY KEY,
  title  TEXT NOT NULL,
  year   INT,
  url    TEXT
);

CREATE TABLE IF NOT EXISTS exercises (
  id                 SERIAL PRIMARY KEY,
  external_id        TEXT UNIQUE,          -- id from free-exercise-db
  name               TEXT NOT NULL,
  primary_muscle     TEXT NOT NULL,
  secondary_muscles  TEXT[] NOT NULL DEFAULT '{}',
  equipment_type     TEXT,                 -- e.g. barbell, cable, machine, body only
  difficulty         TEXT CHECK (difficulty IN ('beginner', 'intermediate', 'expert')),
  movement_pattern   TEXT                  -- tagged after import: horizontal_push, squat, hinge, ...
);

CREATE TABLE IF NOT EXISTS equipment (
  id              SERIAL PRIMARY KEY,
  gym_id          INT NOT NULL REFERENCES gyms(id),
  name            TEXT NOT NULL,
  equipment_type  TEXT NOT NULL,           -- matches exercises.equipment_type
  status          TEXT NOT NULL DEFAULT 'working' CHECK (status IN ('working', 'broken', 'in_repair')),
  status_updated_by INT REFERENCES users(id),  -- must be a manager
  status_updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS equipment_gym_idx ON equipment(gym_id);

CREATE TABLE IF NOT EXISTS exercise_equipment (
  exercise_id   INT NOT NULL REFERENCES exercises(id),
  equipment_id  INT NOT NULL REFERENCES equipment(id),
  PRIMARY KEY (exercise_id, equipment_id)
);

CREATE TABLE IF NOT EXISTS medical_rules (
  id          SERIAL PRIMARY KEY,
  condition   TEXT NOT NULL,               -- e.g. hypertension, shoulder_injury
  action      TEXT NOT NULL CHECK (action IN ('block', 'limit_intensity', 'recommend')),
  params      JSONB NOT NULL DEFAULT '{}', -- e.g. {"max_pct_1rm": 60, "avoid_valsalva": true}
  rationale   TEXT NOT NULL,
  source_id   INT NOT NULL REFERENCES sources(id)
);

CREATE TABLE IF NOT EXISTS medical_rule_exercises (
  rule_id           INT NOT NULL REFERENCES medical_rules(id),
  exercise_id       INT REFERENCES exercises(id),
  movement_pattern  TEXT,                  -- rule may target a whole pattern instead of one exercise
  CHECK (exercise_id IS NOT NULL OR movement_pattern IS NOT NULL)
);

CREATE TABLE IF NOT EXISTS training_guidelines (
  id                SERIAL PRIMARY KEY,
  goal              TEXT NOT NULL,
  level             TEXT NOT NULL,
  sets_min          INT, sets_max INT,
  reps_min          INT, reps_max INT,
  pct_1rm_min       INT, pct_1rm_max INT,
  rest_seconds_min  INT, rest_seconds_max INT,
  weekly_sets_per_muscle INT,
  days_per_week     INT,
  source_id         INT NOT NULL REFERENCES sources(id)
);

CREATE TABLE IF NOT EXISTS health_questionnaires (
  id                   SERIAL PRIMARY KEY,
  user_id              INT NOT NULL REFERENCES users(id),
  answers              JSONB NOT NULL,     -- PAR-Q+ answers + declared conditions
  red_flag             BOOLEAN NOT NULL DEFAULT false,
  doctor_clearance_at  TIMESTAMPTZ,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS plans (
  id          SERIAL PRIMARY KEY,
  gym_id      INT NOT NULL REFERENCES gyms(id),
  user_id     INT NOT NULL REFERENCES users(id),
  week_start  DATE NOT NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS plan_items (
  id            SERIAL PRIMARY KEY,
  plan_id       INT NOT NULL REFERENCES plans(id) ON DELETE CASCADE,
  day_of_week   INT NOT NULL CHECK (day_of_week BETWEEN 0 AND 6),
  exercise_id   INT NOT NULL REFERENCES exercises(id),
  sets          INT NOT NULL,
  reps          TEXT NOT NULL,             -- "8-12"
  rest_seconds  INT NOT NULL,
  reason        TEXT NOT NULL              -- "why this exercise"
);

CREATE TABLE IF NOT EXISTS equipment_reports (
  id            SERIAL PRIMARY KEY,
  gym_id        INT NOT NULL REFERENCES gyms(id),
  equipment_id  INT NOT NULL REFERENCES equipment(id),
  reporter_id   INT NOT NULL REFERENCES users(id),
  kind          TEXT NOT NULL CHECK (kind IN ('broken', 'working')),
  reliability   NUMERIC(4,3),              -- 0..1, computed by the reliability engine
  confirmed     BOOLEAN,                   -- set later when a manager acts; feeds reporter accuracy
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS reports_gym_equipment_idx ON equipment_reports(gym_id, equipment_id, created_at DESC);

-- Read-only MCP role (exists only in local Docker). Excludes users.password_hash and
-- health_questionnaires (medical data). Keep this list explicit when adding tables.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'jimboost_ro') THEN
    GRANT SELECT ON gyms, sources, exercises, equipment, exercise_equipment, medical_rules,
                    medical_rule_exercises, training_guidelines, plans, plan_items, equipment_reports
      TO jimboost_ro;
    GRANT SELECT (id, gym_id, email, display_name, role, goal, level, created_at) ON users TO jimboost_ro;
  END IF;
END $$;
-- Read-only role used by the Postgres MCP server (Claude Code). Local development only.
-- Table/column grants are applied at the end of schema.sql so that password hashes and
-- health questionnaires are NEVER readable by this role.
CREATE ROLE jimboost_ro WITH LOGIN PASSWORD 'jimboost_ro';
GRANT CONNECT ON DATABASE jimboost TO jimboost_ro;
GRANT USAGE ON SCHEMA public TO jimboost_ro;
-- Defense in depth: read-only enforced by the database itself, not only by the MCP server.
ALTER ROLE jimboost_ro SET default_transaction_read_only = on;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
