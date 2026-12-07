---
name: add-api-endpoint
description: Use when adding or changing a JimBoost REST endpoint in server/src/routes. Walks through auth, role guard, tenant scoping, validation, engine call, persistence, real-time broadcast and tests.
---

# Add an API endpoint

1. **Route file** in `server/src/routes/<resource>.js`, exporting an Express `Router`. Mount it in `server/src/app.js` behind `authenticate` and `tenantScope`:
   `app.use('/api/<resource>', authenticate, tenantScope, router);`
2. **Role guard**: add `requireRole('manager')` to any handler that changes equipment status, inventory, or shows the manager dashboard.
3. **Validate** body/params at the top of the handler. On failure: `res.status(400).json({ error: { code: 'VALIDATION', message } })`.
4. **Query** with parameterized SQL and `gym_id = $1` using `req.gymId` (never a gym id from the request). For lookups by id: `WHERE id = $2 AND gym_id = $1`, return 404 if missing.
5. **Logic** goes in a pure engine (`server/src/engines/`) if it is a decision (plan, substitution, rules, reliability); the route only loads data, calls the engine, saves the result.
6. **Real-time**: if the change affects other gym members, emit to `gymRoom(req.gymId)` (see the `add-realtime-event` skill).
7. **Tests** in `server/tests/<resource>.test.js` with supertest:
   - happy path
   - 401 without token
   - 403 for wrong role (if guarded)
   - **cross-tenant**: a user from gym B gets 404/403 on gym A's resource
8. Add the request to the team Postman collection.
9. Run `npm test -w server`, then the `tenant-isolation-auditor` agent.
