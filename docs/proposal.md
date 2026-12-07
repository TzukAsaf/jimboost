# Project proposal — summary

*Specialization: Full Stack Development. Original proposal (Hebrew PDF) is kept by the team, outside the repo, because it contains personal details.*

## Goal
A personal-trainer app that knows the trainee's gym and adapts training in real time to their body (health status and goals), to research, and to what is happening in the gym right now.

## What exists today and why it is not enough
| Family | Examples | Good | Missing |
|---|---|---|---|
| Personal training apps | JEFIT, Fitbod | Personalization, automatic progression | Equipment list is manual and static; no live broken/busy status; no built-in medical handling |
| Gym management systems | Arbox, Mindbody | Classes, memberships, payments, member app | No automatic personal-plan engine; not connected to equipment status |
| QR maintenance systems | UpKeep, FitOps, FitnessEMS | Fast fault reporting tied to the right machine | Report stops at staff; no community verification; reporter gets no alternative exercise |

The data exists but is split across three systems that don't talk. JimBoost joins them: personal plan + live equipment status + gym management.

## The problem
A trainee gets a plan that doesn't know their gym. At a broken machine, the workout stops and they don't know what to substitute. Trainees with medical limitations (e.g. high blood pressure, shoulder injury) receive exercises that may hurt them.

## The solution — four components
1. **Plan from gym equipment** — only machines the manager defined as working.
2. **Research-based medical adaptation** — health questionnaire + rules engine (block, cap intensity, recommend strengthening). Each rule stored with its research source.
3. **Real-time substitution** — manager reports a fault → trainee instantly gets an alternative for the same muscle group. Only the manager changes machine status.
4. **Waze-style community verification** — trainees report whether a machine is still broken; each report gets a reliability score that helps the manager decide.

## Deliverables
- Mobile-friendly trainee platform
- Gym-manager portal
- API server: plan-building engine, substitution engine, rules engine, community verification
- Tagged equipment database; medical & training rules databases with sources

## Data sources
| Store | Contents | How it is loaded |
|---|---|---|
| Exercises | name, primary & secondary muscles, equipment type, difficulty, movement pattern | One-time seed import from the `free-exercise-db` JSON, then movement-pattern tagging |
| Medical rules | condition, action (block / cap intensity / recommend strengthening), affected exercises, source | Manual entry from PAR-Q+ and ACSM guidelines |
| Training research | goal & level → sets, reps, %1RM, rest, weekly volume, frequency | Manual entry from the ACSM 2026 position stand and meta-analyses |
| Sources | study/guideline name, year, link | Every rule in both rule stores points to a record here |

**Test data:** a sample gym with equipment inventory, synthetic users with varied medical profiles, and simulated reports (including false reports) to calibrate reliability thresholds. Plans are also reviewed by a certified fitness trainer.

## Functional description
**Trainee**
1. Signs up, picks a gym, fills the health questionnaire, sets goal and level.
2. Red flag → doctor clearance required before a plan is built.
3. Gets a weekly plan (exercises, sets, reps, rest) with a "why this exercise" explanation per item.
4. Broken machine → alternative exercise. Engine filters medically forbidden → broken equipment → ranks by similarity (primary muscle, secondary muscles, movement pattern, difficulty).
5. At a machine marked broken, asked "still broken?" — answers with one tap.
6. Marking a broken machine as working notifies the manager.
7. Can report a machine as broken → manager is notified; only the manager confirms.
8. The system adapts to reported limitations and is not medical advice.

**Gym manager**
1. Defines the equipment inventory and its status.
2. Sees faults in real time on a dashboard with each report's reliability score.
3. Marks a machine "in repair" or "fixed" — update reaches all trainees immediately.
4. Receives user updates on machines fixed / broken.

## Technology
Full-stack JavaScript, multi-tenant (all data filtered by gym). React + PWA client; Node.js + Express REST API; PostgreSQL; Socket.io (room per gym); JWT + bcrypt with role-based access (trainee, manager). Git/GitHub, VS Code, Postman, Docker for the local DB; deploy to Render (server) and Vercel (client).
