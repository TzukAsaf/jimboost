# Contributing

1. Pick an issue from the GitHub project board and assign yourself.
2. `git switch -c feat/<short-name>` from an up-to-date `main`.
3. Commit with Conventional Commits (`feat: add substitution ranking`).
4. Run `npm test` locally. For rules/engine work run the `medical-safety-reviewer` agent; for routes/queries/sockets run `tenant-isolation-auditor`.
5. Open a PR using the template; at least one teammate approves before merge. CI must be green.
6. Never commit `.env` files or real user data. Test data is synthetic only.
