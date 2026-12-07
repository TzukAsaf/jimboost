# Architecture

```
┌────────────────────────┐        REST (JWT)        ┌──────────────────────────────┐
│ client/ (React PWA)    │ ───────────────────────▶ │ server/ (Express)            │
│  • Trainee app (mobile)│                          │  routes/  auth, gyms,        │
│  • Manager portal      │ ◀─────── Socket.io ───── │           equipment, plans,  │
└────────────────────────┘   room "gym:<gymId>"     │           reports, questionnaire
                                                    │  engines/ (pure functions)   │
                                                    │   planBuilder                │
                                                    │   substitution               │
                                                    │   medicalRules               │
                                                    │   reliability                │
                                                    │  realtime/ socket handlers   │
                                                    └──────────────┬───────────────┘
                                                                   │ pg
                                                          ┌────────▼────────┐
                                                          │ PostgreSQL      │
                                                          └─────────────────┘
```

## Engines (server/src/engines)
Pure functions — no DB or network — so they can be unit-tested with synthetic data.

| Engine | Input | Output |
|---|---|---|
| `medicalRules` | questionnaire answers, rules | `{ redFlag, blockedExerciseIds, intensityCaps, recommendations }` |
| `planBuilder` | goal, level, guidelines, working equipment, exercises, medical result | weekly plan items, each with `reason` |
| `substitution` | target exercise, candidates, broken equipment ids, medical result | ranked alternatives with similarity score |
| `reliability` | report, reporter history, other recent reports | score 0–1 + explanation |

### Substitution algorithm (fixed order)
1. Remove exercises blocked by medical rules.
2. Remove exercises that need equipment whose status ≠ `working`.
3. Score the rest: primary muscle match (highest weight) → secondary-muscle overlap → same movement pattern → difficulty distance.

### Reliability score (first version, to calibrate with simulated data)
Inputs: reporter's historical accuracy (reports later confirmed by the manager), agreement with other reports in a time window, recency, and whether the reporter is checked in at that gym. Output helps the manager; it never changes `equipment.status`.

## Multi-tenancy
- `gym_id` on every tenant table; `tenantScope` middleware puts `req.user.gymId` on the request.
- Queries always include `WHERE gym_id = $n` with the value from the JWT.
- Socket connections authenticate with the same JWT and join only `gym:<gymId>`.

## Auth
JWT (short-lived access token) + bcrypt password hashes. Roles: `trainee`, `manager`. `requireRole('manager')` guards equipment-status changes and the dashboard.

## Real-time events
| Event | Direction | Payload |
|---|---|---|
| `equipment:status` | server → gym room | `{ equipmentId, status, updatedAt }` |
| `report:new` | server → managers in gym room | `{ reportId, equipmentId, kind, reliability }` |
| `equipment:verify` | server → trainee | `{ equipmentId }` ("still broken?") |
