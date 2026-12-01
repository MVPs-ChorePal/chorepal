# ChorePal Test Results

**As of:** 2026-11-26

All 21 critical test cases, 120 app tests and 149 backend checks pass. The critical cases, with their screenshots, are in [critical-test-cases.md](../Test%20Cases/critical-test-cases.md). The security review is in [security-review.md](security-review.md).

| Suite | Test cases | Passed | Failed |
| --- | --- | --- | --- |
| [Critical test cases](../Test%20Cases/critical-test-cases.md) (run on a phone, with screenshots) | 21 | 21 | 0 |
| App tests (Jest, `Application/Frontend/__tests__`) | 120 | 120 | 0 |
| Backend checks (API, database, S3, email) | 149 | 149 | 0 |
| Login migration checks (production-shaped data) | 12 | 12 | 0 |
| Type-check (`tsc --noEmit`) | — | no errors | — |

## Test environment

The backend tests ran against a local copy of the backend in Docker, never against production data.

| Part | What was used |
| --- | --- |
| Database, Auth, API | Supabase local stack in Docker Desktop (WSL 2), built from the same migrations as production |
| Edge functions | Run locally with `supabase functions serve` (Deno) |
| Photo storage | The real private AWS S3 bucket. Test photos used chore ids 900001 and up, and were deleted after each run |
| AI check | The real Claude API. The steps that need a Claude verdict were verified by the team in the app against production |
| Email | Mailpit (the local stack's mail catcher) for the automated checks; real Gmail SMTP tested separately |
| App | Jest, React Native Testing Library, TypeScript compiler, ESLint |
| Production | Read-only checks: migration history, deployed function versions, secrets, Supabase's security advisor |

## App tests

All 120 app tests in 17 files pass, and they cover 81% of the app's lines. Each test renders a screen with a fake Supabase client and checks what the screen sends and where it navigates.

| Coverage | Covered | Total | Percent |
| --- | --- | --- | --- |
| Lines | 983 | 1,212 | 81.1% |
| Statements | 1,061 | 1,378 | 77.0% |
| Functions | 227 | 310 | 73.2% |
| Branches | 714 | 1,034 | 69.1% |

| Area | Files | Test cases |
| --- | --- | --- |
| Sign in, sign up, forgot password, join household | 4 | 38 |
| Child screens | 5 | 25 |
| Parent screens | 8 | 57 |

The TypeScript compiler reports no errors. ESLint reports 6 errors and 23 warnings. All of them are code-style rules from the React compiler plugin, such as calling `setState` inside an effect, and none affects security.

## Backend checks

All 149 backend checks pass. Each check calls the API the way the app, or someone attacking it, would and compares the response with the expected result.

| Group | What it checks | Checks | Passed |
| --- | --- | --- | --- |
| U | Photo upload links: only the assigned child, only JPEG/PNG up to 5 MB, right chore state | 11 | 11 |
| G | Photo view links: only the chore's family gets signed links | 6 | 6 |
| S | AWS credentials accepted by S3 | 1 | 1 |
| V | AI check refuses wrong users, wrong attempts and repeat checks | 6 | 6 |
| D | A child going around the app straight to the database (coins, role, family, approvals) | 10 | 10 |
| R | Signup rules: no starting coins, no joining another family, no made-up roles | 8 | 8 |
| E | End to end: real photos to S3, AI verdict, parent approval, coins, rewards | 23 | 23 |
| F | Tampering: reused photos, another chore's photos, overwriting the AI verdict | 10 | 10 |
| M | Profile email only changes through Supabase Auth | 7 | 7 |
| C | Browser access only from allowed websites (CORS) | 1 | 1 |
| P | Parent edit profile: password re-check, duplicates refused, notice emails, other devices signed out | 28 | 28 |
| K | Photo keys: only the exact server format is accepted | 10 | 10 |
| X | Stuck-chore reset in the photo-key migration | 6 | 6 |
| W | One parent per household, username logins, reset codes emailed to the parent | 21 | 21 |
| L | The old `link-child-email` function is gone | 1 | 1 |

11 of the checks need a verdict from Claude (E7–E10, E15, E18, E21, E22, F2, F3, F8). They were verified by the team in the app against production. In those tests the AI refused a reused photo and an unfinished chore, passed a cleaned one, and the parent's approval paid out the coins.

## Migration checks

Both migrations that change existing production data were tested on local data shaped like production's before being pushed. Read-only queries on production first counted the real cases (for example, how many children used each kind of login address), so the test data covered each one.

| Migration | What it changes | How it was tested | Result |
| --- | --- | --- | --- |
| `20261124120000_drop_legacy_photo_keys` | Production had 109 photo keys in an old format. Chores not yet approved that used them go back to To-Do (9 pending, 1 completed); approved chores are left alone | Fake chores with old and new keys in every state, the reset step run on them, then a child restarting a reset chore | 6 of 6 passed. In production all 10 chores were reset and none are stuck |
| `20261126120000_children_only_join_and_private_logins` | Moves every child to the login address `username@chorepal.internal` (production had 9 parent-linked addresses and 5 children's own emails), and renames one household-less account that shared a username | Local database rebuilt without this migration, accounts made like production's, then the migration applied | 12 of 12 passed. Same passwords still work, old addresses stop working, coins and chores untouched |

Every migration was also replayed on an empty local database (`supabase db reset`) to confirm the whole history applies cleanly.

## How to run the tests

App tests, from `Application/Frontend`:

```bash
npm test          # all app tests
npx jest --coverage
npx tsc --noEmit  # type-check
npm run lint
```

Backend checks need Docker Desktop and the Supabase CLI. The shell scripts that seed the test families and run the 149 checks are not in the repo yet. The local stack they run against starts from `Application/Backend`:

```bash
npx supabase start
npx supabase functions serve --env-file supabase/functions/.env
```

`supabase/functions/.env` holds the AWS, Anthropic and SMTP settings for local runs and is git-ignored. For the local mail catcher, use `SMTP_HOST=supabase_inbucket_Backend`, `SMTP_PORT=1025` and `SMTP_INSECURE=true`.

On Windows, `supabase start` can fail with "ports are not available" on port 54322. Windows reserves port ranges after some restarts. To fix it, run this once in an admin PowerShell, then start again:

```powershell
net stop winnat; net start winnat
```
