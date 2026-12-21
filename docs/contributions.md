# Team contribution guide

| Student | Proposed branch | Primary ownership |
| --- | --- | --- |
| [Member 1] | feature/database | SQL, ERD, schema and data integrity checks |
| [Member 2] | feature/admin | Admin routes and reports, inventory and receiving checks |
| [Member 3] | feature/customer | Account and customer routes, cart and checkout checks |
| [Member 4] | feature/frontend | Templates, static files, browser checks and integration |

Member 4 coordinates shared app/bootstrap changes with members 2 and 3. All four review the transactions and normalization and participate in the demo. After review, record each member's actual contribution and link its commits or PR. The initial AI-assisted baseline is attributed as such.

1. Clone the shared repository with `git clone <url>`. Open the project and run `git switch main`, then `git pull --ff-only`.
2. Switch to your feature branch or create it with `git switch -c feature/<module>`. Review and edit your files.
3. Run the relevant tests. Inspect changes with `git status` and `git diff`. Stage reviewed paths with `git add <paths>`.
4. Commit using your own authenticated identity with a descriptive message. Synchronize with `git fetch origin` and merge `origin/main` into your branch. Resolve conflicts by reviewing both changes, staging the intended result, then completing the merge and rerunning checks.
5. Push your branch with `git push -u origin feature/<module>` after the repository is configured and access is granted. Open a PR into main. Ask another member to review the implementation and evidence.
6. Merge reviewed PRs through the shared repository. Pull main, verify a fresh setup and update the report with actual work.

Pending from the group are the group ID, names and student IDs, four GitHub usernames, repository URL or owner and name, and authorization to push.
