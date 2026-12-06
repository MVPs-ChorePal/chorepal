# Contributions

## Fritzgerald Diabe

**~80 commits, Sep 23 – Nov 11.**

### Data model & household system
- Designed the `family_id` model (replacing a single account owner) and built the create-household / join-household flow with a shareable secret code.
- Added the `families` table and documented `chore_analysis`, `rewards`, `transactions.reward_id`, and `users.avatar_url` as migrations.

### Security & access control
- Fixed an RLS leak where looking up a household by its secret code required reading the entire `users` table; added the migration to close it.
- Added RLS policies for `rewards`/`transactions` and removed redundant duplicate policies.
- Opened up chore and `chore_analysis` visibility so any parent in a household — not just the one who created a chore — can see and manage it, with matching RLS.

### Authentication
- Replaced system alerts with inline error messages and added submit validation (email format, password length) on login/signup.
- Built username-based login for children (synthesized internal email, `find_email_by_username` RPC), including a backfill migration for existing accounts.
- Let users choose and validate their own username at signup, rejecting duplicates.
- Added a forgot-password flow for both parents and children, routing child recovery emails to their parent's real inbox.

### Chores
- Built out the chores tabs and let parents edit/delete chores they created (scoped to due date and reward) with matching RLS.
- Added chore checklist persistence and display, optional rejection notes, and a web fallback for the due-date picker.
- Fixed several correctness bugs: a UUID passed into a bigint `chores.id` column, an inverted status check that trapped the child's photo-capture flow, and a missing `description` column breaking chore creation.

### AI verification pipeline
- Replaced AWS Rekognition with Claude vision for before/after chore verification.
- Required explicit reasoning in the AI's verdict to reduce false positives, and fixed silent verification failures on web.

### Parent dashboard & activity feed
- Replaced a static placeholder "requests" card with the household's real reward/chore activity.
- Fixed a missing `created_at` default that caused bogus dates, and scoped the recent-activity feed to reward redemptions.
- Replaced 1-second polling with a realtime Supabase subscription.

### Navigation & UI fixes
- Resolved a recurring back-button bug (overlap, vanishing icon, Android alert dismissal, stale navigation stack after logout) across several iterations.
- Fixed FAB placement, outline-button sizing, a web `Share` crash, and a deprecated `pointerEvents` usage.

### Infrastructure & testing
- Aligned Expo, Expo Router, and React Native to their SDK 58 expected patch versions and fixed the routes that broke as a result.
- Added the `expo-camera` config plugin for standalone builds.
- Added the project's first Jest/RNTL test suite, then extended coverage to the full auth flow and reward creation.
