# ChorePal Maintenance Manual

**Version:** 2.0
**Team:** MVPs (Rue Desta, Mario Nolasco-Cortez, Abdulazeez Maiyegun, Fritzgerald Diabe, Mark Oluoni)
**Date:** 11/30/2026

This manual is for the people who run and maintain ChorePal: setting it up, keeping it healthy, fixing problems and planning what comes next. For how parents and kids use the app, see the [User Manual](user-manual.md).

---

## Table of Contents

- [Section I: Introduction](#section-i-introduction)
  - [1.1 Application Purpose and Scope](#11-application-purpose-and-scope)
  - [1.2 Architecture](#12-architecture)
  - [1.3 Technology Stack](#13-technology-stack)
- [Section II: Installation, Configuration and Execution](#section-ii-installation-configuration-and-execution)
  - [2.1 Workstation Setup](#21-workstation-setup)
  - [2.2 Setting Up the System](#22-setting-up-the-system)
  - [2.3 Configuration and Secrets](#23-configuration-and-secrets)
  - [2.4 Running a Local Copy for Testing](#24-running-a-local-copy-for-testing)
- [Section III: Routine Maintenance and Monitoring](#section-iii-routine-maintenance-and-monitoring)
  - [3.1 Database Changes and Backups](#31-database-changes-and-backups)
  - [3.2 Log Monitoring](#32-log-monitoring)
  - [3.3 Dependencies and Infrastructure](#33-dependencies-and-infrastructure)
  - [3.4 Security Audit and Key Rotation](#34-security-audit-and-key-rotation)
  - [3.5 Maintenance Schedule](#35-maintenance-schedule)
- [Section IV: Troubleshooting](#section-iv-troubleshooting)
- [Section V: Future Implementation and Scalability](#section-v-future-implementation-and-scalability)
  - [5.1 Bug Tracking Workflow](#51-bug-tracking-workflow)
  - [5.2 Scalability Roadmap](#52-scalability-roadmap)

---

## Section I: Introduction

### 1.1 Application Purpose and Scope

**ChorePal** is a cross-platform mobile app for managing household chores. Parents create chores and rewards. Kids prove each chore with a before and an after photo, which an AI model (Claude) compares to check the work was really done. The parent then approves the chore, and the kid is paid in coins they spend in a household reward shop.

The system supports many families at once and keeps each household's data separate. Every table is protected by row-level security in the database, so one family can never see another's chores, photos, coins or rewards.

### 1.2 Architecture

ChorePal is **serverless**: there is no app server to run. It has four parts:

| Part | What it does |
| --- | --- |
| **Mobile app** (React Native + Expo) | The screens for parents and kids, including the camera. It talks to Supabase directly with the user's login, so the database's security rules apply to every request. |
| **Database** (Supabase PostgreSQL) | Stores families, users, chores, attempts, rewards and the coin ledger. Row-level security policies decide who can read or write each row. Sensitive changes (approving chores, paying coins, redeeming rewards, joining a household) only happen inside database functions that check the caller first. |
| **Edge functions** (Supabase, Deno) | Server code for anything that needs a secret key: signed S3 links for photos, the Claude photo check, profile changes and kids' password-reset emails. Secrets never reach the app. |
| **Outside services** | AWS S3 (private photo storage), the Anthropic Claude API (photo check) and an SMTP mail server (account emails). |

How a chore moves through the system:

1. The parent creates a chore (status **todo**).
2. The kid asks `get-upload-url` for a signed link, uploads the before photo straight to S3, and the database function `start_chore` moves the chore to **pending**.
3. The kid uploads the after photo the same way and calls `verify-with-ai`. The function downloads both photos from S3, asks Claude to compare them, and saves the verdict. If Claude says it's done, the chore moves to **completed**. If not, it stays **pending** with feedback for the kid.
4. The parent views the photos through short-lived links from `get-photo-urls`, then calls `approve_chore` (status **approved**, coins paid) or `reject_chore` (back to **pending** with a note).

### 1.3 Technology Stack

| Area | Technology |
| --- | --- |
| Framework | React Native 0.88 with Expo SDK 58, React 19, TypeScript 6 |
| Navigation | Expo Router (file-based), with separate `(parent)` and `(child)` route groups |
| Database and login | Supabase: PostgreSQL 17, Auth, Realtime (the home screens update live when chores change) |
| Server code | Supabase Edge Functions (Deno): `get-upload-url`, `get-photo-urls`, `verify-with-ai`, `update-profile`, `child-reset-code` |
| AI photo check | Anthropic Claude API (Messages API with images), model `claude-haiku-4-5-20251001` |
| Photo storage | AWS S3, a **private** bucket; uploads and views use signed links that expire |
| Email | SMTP over port 465 (Gmail with an app password), sent from the edge functions |
| Testing | Jest and React Native Testing Library; a local Supabase stack in Docker for backend checks |

---

## Section II: Installation, Configuration and Execution

### 2.1 Workstation Setup

Install the following on the maintainer's computer:

1. **Node.js** (current LTS, version 20 or newer) and npm, to run the app and the Supabase CLI.
2. **Git**, to get the code and stay in sync with `main`.
3. **Docker Desktop**, only for running a local copy of the backend (see [2.4](#24-running-a-local-copy-for-testing)).
4. **Expo Go** on a phone, to open the app while developing.

The Supabase CLI doesn't need a separate install. It runs through `npx supabase`.

You also need access to the Supabase project, the AWS account that owns the photo bucket, and the Anthropic Console.

### 2.2 Setting Up the System

1. **Get the code and install the app's packages:**

   ```bash
   git clone https://github.com/MVPs-ChorePal/chorepal.git
   cd chorepal/Application/Frontend
   npm install
   ```

2. **Connect the Supabase CLI to the project** (from `Application/Backend`):

   ```bash
   cd ../Backend
   npx supabase login
   npx supabase link --project-ref <project-ref>
   ```

   The project ref is in the Supabase dashboard URL and under **Project Settings → General**.

3. **Build the database** by applying every migration in `supabase/migrations`:

   ```bash
   npx supabase db push --remote
   ```

4. **Set the server secrets** (see [2.3](#23-configuration-and-secrets) for the full list):

   ```bash
   npx supabase secrets set ANTHROPIC_API_KEY=... MY_AWS_ACCESS_KEY_ID=... MY_AWS_SECRET_ACCESS_KEY=...
   ```

5. **Deploy the edge functions:**

   ```bash
   npx supabase functions deploy
   ```

   This deploys all five functions with the settings in `supabase/config.toml`. Each function turns off Supabase's built-in login check (`verify_jwt = false`) and checks the caller itself. To deploy one function, add its name, for example `npx supabase functions deploy verify-with-ai`.

6. **Configure Supabase Auth email** in the dashboard under **Authentication → Emails → SMTP Settings**, using the same mail account as the `SMTP_*` secrets. Supabase uses it for parents' password-reset codes.

7. **Run the app** (from `Application/Frontend`):

   ```bash
   npx expo start
   ```

   Scan the QR code shown in the terminal with Expo Go (Android) or the Camera app (iPhone), or press `w` to open it in a web browser. If the app acts strangely after pulling new code, clear the cache with `npx expo start -c`.

### 2.3 Configuration and Secrets

**The app** reads two values from `Application/Frontend/.env`, which is committed and needs no setup. Both are public by design, because they ship inside every copy of the app:

| Variable | Value |
| --- | --- |
| `EXPO_PUBLIC_SUPABASE_URL` | The project's URL |
| `EXPO_PUBLIC_SUPABASE_KEY` | The Supabase **publishable** key (never the secret or service role key) |

To point the app somewhere else on your own machine, for example a local stack, create `Application/Frontend/.env.local`. It overrides `.env` and is git-ignored. Never put a secret in either file.

**The edge functions** read these secrets. They are set with `npx supabase secrets set NAME=value` and never go in the repository:

| Secret | Used for |
| --- | --- |
| `MY_AWS_ACCESS_KEY_ID`, `MY_AWS_SECRET_ACCESS_KEY` | The AWS IAM user that signs S3 links |
| `MY_AWS_REGION`, `MY_AWS_S3_BUCKET_NAME` | Where the private photo bucket is |
| `ANTHROPIC_API_KEY` | The Claude photo check |
| `SMTP_HOST`, `SMTP_PORT` (465), `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM` | Profile-change notices and kids' reset codes (Supabase blocks ports 25 and 587) |
| `ALLOWED_ORIGINS` (optional) | Comma-separated websites allowed to call the functions from a browser. Defaults to local Expo web only |

`SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are provided to the functions by Supabase automatically.

`npx supabase secrets list` shows which secrets are set. It only shows a fingerprint (SHA-256 digest) of each value, never the value itself.

### 2.4 Running a Local Copy for Testing

Test database and function changes on a local copy before touching production. From `Application/Backend`, with Docker Desktop running:

```bash
npx supabase start                    # local database, auth, API and a mail catcher
npx supabase functions serve --env-file supabase/functions/.env
```

- `supabase/functions/.env` holds the secrets for local runs and is git-ignored. To send mail to the local mail catcher (Mailpit, at `http://127.0.0.1:54324`), use `SMTP_HOST=supabase_inbucket_Backend`, `SMTP_PORT=1025` and `SMTP_INSECURE=true`.
- To point the app at the local stack, put the local URL and publishable key (printed by `supabase start`) in `Application/Frontend/.env.local`.
- `npx supabase db reset` rebuilds the local database from all migrations. It's a quick way to check that the migration history still applies cleanly.

App tests run without Docker, from `Application/Frontend`:

```bash
npm test          # Jest + React Native Testing Library
npx tsc --noEmit  # type-check
npm run lint
```

Test results and the security review are in [`Testing/Test Results`](../Testing/Test%20Results/).

---

## Section III: Routine Maintenance and Monitoring

### 3.1 Database Changes and Backups

**Changing the schema.** Every database change is a migration file in `Application/Backend/supabase/migrations`, named with a timestamp. Never change production tables by hand in the dashboard, or the migrations and production will drift apart.

1. Create a new file, for example `20261201120000_add_chore_notes.sql`.
2. Test it locally: `npx supabase migration up`, then `npx supabase db reset` to replay the whole history.
3. If the migration changes existing data, first count the affected rows in production with a read-only query, and test with local data shaped like those rows.
4. Apply it to production: `npx supabase db push --remote`.
5. Update [`Application/Backend/Database/schema.sql`](../Application/Backend/Database/schema.sql), the readable summary of the live schema.

Use `--remote` with `db push`. While a local stack is running, `db push` targets the local database by default.

**Backups.** On the 1st of every month, save a copy of the schema and the data:

```bash
npx supabase db dump --linked -f backup-schema.sql
npx supabase db dump --linked --data-only -f backup-data.sql
```

The data dump contains families' personal information (names, emails, chores). Keep it somewhere private, never in the repository. If the project moves from the Free plan to Pro, Supabase takes daily backups automatically, and **Point-in-Time Recovery** can be turned on in the dashboard to restore to any second.

Photos are not in the database dump. They live in S3 (see [3.3](#33-dependencies-and-infrastructure)).

### 3.2 Log Monitoring

Check the edge function logs weekly, and whenever users report a problem: in the Supabase dashboard, open **Edge Functions**, choose a function, then **Logs**.

To find failed requests across all functions, run this in **Logs → Logs Explorer**:

```sql
select timestamp, m.function_id, response.status_code, m.execution_time_ms
from function_edge_logs
  cross join unnest(metadata) as m
  cross join unnest(m.response) as response
where response.status_code >= 400
order by timestamp desc
limit 100;
```

What to look for:

- **`verify-with-ai` errors (status 500):** usually the Claude API key, Anthropic account credit or S3 access. The function logs the exact error from Claude or S3.
- **`update-profile` or `child-reset-code` errors:** usually the mail server. A `535` error means the SMTP username or password is wrong.
- **Slow photo checks:** `verify-with-ai` normally finishes in a few seconds. If it's consistently slow, check Anthropic's status page and the size of the photos being uploaded.
- **Many 403 responses:** someone calling functions for chores that aren't theirs. A few are normal. A steady stream from one account is worth investigating.

Also check **Authentication → Users** occasionally for unusual sign-up activity.

### 3.3 Dependencies and Infrastructure

- **App packages:** every quarter, update Expo with `npx expo install --fix`, run `npm audit`, then run the tests. Expo SDK upgrades follow Expo's own upgrade guide.
- **Edge function imports:** the functions import fixed versions, so nothing changes until someone updates them. Every quarter, check for newer stable versions of:
  - `@aws-sdk/client-s3` and `@aws-sdk/s3-request-presigner` (3.433.0)
  - `@supabase/supabase-js` (2.118.0)
  - Deno `std` (0.224.0) and `denomailer` (1.6.0)

  Redeploy and re-test after updating.
- **Claude model:** `verify-with-ai` uses `claude-haiku-4-5-20251001`. Anthropic retires older models over time, so check their model deprecation page twice a year. Update `CLAUDE_MODEL` in `verify-with-ai/index.ts` and the readable copy in `Application/AI/claude-verification.ts`.
- **Claude spending:** set a monthly spend limit and email alerts in the Anthropic Console. Each photo check is one paid API call.
- **S3 storage:** deleting a chore removes its database rows but **not** its photos in S3. To keep costs down, add a lifecycle rule in the S3 console (**Bucket → Management → Lifecycle rules**) that deletes or archives objects under `chores/` after 90 days. Keep the bucket's **Block all public access** setting on; photos are only ever served through signed links.
- **S3 CORS:** only needed for the web version of the app. The bucket's CORS rules must allow `PUT` and `GET` from the app's web address.

### 3.4 Security Audit and Key Rotation

**If a key may have leaked, or someone with access leaves the team,** replace every key they could have seen:

1. **AWS:** in **IAM → Users →** (the ChorePal user) **→ Security credentials**, create a new access key and deactivate the old one. Then:

   ```bash
   npx supabase secrets set MY_AWS_ACCESS_KEY_ID=<new> MY_AWS_SECRET_ACCESS_KEY=<new>
   ```

   Test a photo upload, then delete the old key in AWS.
2. **Anthropic:** in the Anthropic Console, create a new API key, run `npx supabase secrets set ANTHROPIC_API_KEY=<new>`, then delete the old key.
3. **Email:** revoke the Gmail app password, create a new one, and update both `SMTP_PASS` and the dashboard's **Authentication → SMTP Settings**.
4. **Supabase:** if the service role (secret) key may have leaked, rotate it under **Project Settings → API Keys**. The publishable key in the app is public by design and doesn't need rotating.
5. **Team access:** remove the person from the Supabase organization, the AWS account, the Anthropic Console and the GitHub repository.

New secrets take effect for edge functions right away; no redeploy is needed.

**Security audit, monthly and after every migration:**

- Run Supabase's security advisor: `npx supabase db advisors --remote --type security`, or open **Advisors → Security Advisor** in the dashboard. The warnings it gives for `approve_chore`, `redeem_reward` and the other app functions are expected: logged-in users are meant to call them, and each one checks the caller's role and household.
- Look for overly open rules with `select tablename, policyname, cmd, qual, with_check from pg_policies where schemaname = 'public';`. No policy should be `USING (true)`, and no policy should be for the `anon` role.
- Make sure the photo bucket is still private.
- Read [`Testing/Test Results/security-review.md`](../Testing/Test%20Results/security-review.md) for the known open risks.

### 3.5 Maintenance Schedule

| How often | Task | Section |
| --- | --- | --- |
| Weekly | Check edge function logs for errors | [3.2](#32-log-monitoring) |
| Monthly | Back up the schema and data | [3.1](#31-database-changes-and-backups) |
| Monthly | Run the security advisor and review policies | [3.4](#34-security-audit-and-key-rotation) |
| Monthly | Check Claude API spending | [3.3](#33-dependencies-and-infrastructure) |
| Quarterly | Update app packages and edge function imports, then run the tests | [3.3](#33-dependencies-and-infrastructure) |
| Twice a year | Check the Claude model isn't being retired | [3.3](#33-dependencies-and-infrastructure) |
| When needed | Rotate keys after a leak or a team member leaving | [3.4](#34-security-audit-and-key-rotation) |
| Every schema change | Write a migration, test it locally, push it, update `schema.sql` | [3.1](#31-database-changes-and-backups) |

---

## Section IV: Troubleshooting

| Problem | Symptom | Cause | Fix |
| --- | --- | --- | --- |
| **Column "does not exist"** | The app or a function reports `42703: column ... does not exist`, though the column is visible in the dashboard | The API's schema cache hasn't picked up a recent change | Run `NOTIFY pgrst, 'reload schema';` in the SQL editor. If it continues, redeploy the edge function. |
| **Infinite recursion in a policy** | Queries fail with `42P17: infinite recursion detected in policy` | A policy on `users` reads the `users` table to find the caller's family, which triggers the same policy again | Use the `current_family_id()` function in the policy, for example `USING (family_id = current_family_id())`. It runs as the owner, so it skips the policy check. |
| **Photos don't load** | Grey placeholders, or "chore photo failed to load" in the logs | The signed links expired, `get-photo-urls` failed, or the S3 photo is missing | Leave and reopen the chore for fresh links. Check the `get-photo-urls` logs and that the `MY_AWS_*` secrets are set. Never make the bucket public. |
| **Photo check always fails** | Kids get "something went wrong checking this photo" | `ANTHROPIC_API_KEY` is wrong or missing, the Anthropic account is out of credit, or the model was retired | Check the `verify-with-ai` logs for the Claude error, then fix the key, add credit or update `CLAUDE_MODEL`. |
| **Emails don't arrive** | No profile-change notice or kid reset code | Wrong SMTP login (a `535` error in the logs), or a missing `SMTP_*` secret | Create a new Gmail app password and set `SMTP_USER` / `SMTP_PASS` again. Use port 465. |
| **Parents' reset codes don't arrive** | The kid reset email works but the parent's doesn't | Supabase Auth's own SMTP settings are missing or wrong (they're separate from the function secrets) | Fill in **Authentication → Emails → SMTP Settings** in the dashboard. |
| **Migration "applied" but production unchanged** | `db push` succeeds but the change isn't live | A local stack was running, so `db push` targeted the local database | Run `npx supabase db push --remote`. |
| **Local stack won't start (Windows)** | `supabase start` says "ports are not available" | Windows reserved the port range after a restart | In an admin PowerShell: `net stop winnat; net start winnat`, then start again. |
| **Browser calls blocked** | The web version can't reach the functions (CORS error in the browser console) | The website isn't in `ALLOWED_ORIGINS` | Add its address: `npx supabase secrets set ALLOWED_ORIGINS=https://...` |
| **App stuck on the loading screen** | The splash screen never moves on | A stale login session on the device | Close and reopen the app, or log out and back in. In development, run `npx expo start -c`. |

---

## Section V: Future Implementation and Scalability

### 5.1 Bug Tracking Workflow

1. **Report:** bugs are logged as GitHub Issues with steps to reproduce, what happened and what should have happened, plus a priority label.
2. **Reproduce:** recreate the bug on a local copy of the backend ([2.4](#24-running-a-local-copy-for-testing)), never with real families' data. Edge function logs and the app's console errors usually point to the cause.
3. **Fix and test:** write the fix on its own branch, for example `fix/photo-placeholder`. Add or update a test that fails without the fix. Run `npm test`, `npx tsc --noEmit` and `npm run lint`.
4. **Review and merge:** open a pull request into `main`. Database changes go in a new migration, never an edited old one.

### 5.2 Scalability Roadmap

- **Publish to the app stores:** build installable versions with Expo Application Services (EAS Build) and release them on the App Store and Google Play, so families no longer need Expo Go.
- **Limit wrong household codes:** guessing household codes has no limit yet. Lock an account out after a few wrong tries, and generate longer codes from a secure random source.
- **Cap AI checks:** each photo check is a paid Claude call with no daily limit. Refuse photos that were already checked, and cap checks per chore, per kid and per day.
- **Stronger passwords:** raise the minimum password length from 6 to 8 characters, and turn on leaked-password protection in Supabase Auth (Pro plan).
- **Smaller photos:** photos are taken at `quality: 0.4` but full resolution. Resizing them on the phone first (for example with `expo-image-manipulator`) would cut upload time, S3 storage and Claude costs.
- **Clean up old photos:** delete a chore's S3 photos when the chore is deleted, and expire old photos automatically.
- **More than one parent:** each household has a single parent account today. A safe invite flow for a second parent would need its own design, since a household code alone isn't proof of being a parent.
- **Notifications:** push notifications when a chore is waiting for approval or a reward needs handing out.
