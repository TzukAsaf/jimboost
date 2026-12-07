---
name: add-realtime-event
description: Use when adding a Socket.io event in JimBoost (equipment status, new report, "still broken?" prompt, manager notifications). Covers room scoping, payload shape, client subscription and tests.
---

# Add a real-time event

1. **Name** it `<domain>:<verb>` (e.g. `equipment:status`, `report:new`) and add it to the events table in `docs/architecture.md`.
2. **Emit only after the DB write succeeds**, from the route/service: `io.to(gymRoom(req.gymId)).emit('equipment:status', payload)`. Never emit to a room derived from client input.
3. **Manager-only events**: managers also join `gym:<gymId>:managers` on connect; emit manager events there.
4. **Payload**: minimal and serializable — ids, new status, timestamp. No personal data about other trainees.
5. **Client**: subscribe in a hook (`useGymSocket`) that connects with the JWT in `auth.token`, and update state (e.g. mark the machine broken and offer the substitute).
6. **Test** with `socket.io-client` against a test server: a member of the same gym receives it, a member of another gym does not.
7. Run the `tenant-isolation-auditor` agent.
