# Contributing

Full process: **[docs/workflow.md](docs/workflow.md)**. Short version:

1. Pick an issue from the project board and assign yourself.
2. M/L feature? Run the `design-review` skill first and get the design approved.
3. `git switch -c feat/<short-name>` from an up-to-date `main`.
4. Code test-first. Commit with Conventional Commits (`feat: add substitution ranking`).
5. Run the `ready-for-pr` skill: tests, size level (S/M/L), the matching reviews, PR description.
6. Open the PR. CI must be green; 1 approval (2 for L). Squash-merge, then delete the branch.
7. Never commit `.env` files or real user data. Test data is synthetic only.
