# Contributions

## Mario Nolasco Cortez

- Researched design for the project and led the overall design direction
- Built the ChorePal design system and transferred it into the codebase
- Created simple but reusable UI components: button, input, pill, category, and reward tile
- Redesigned the authentication flow: sign up, login, and join household screens
- Designed and updated the child home screen and the chores view
- Unified the layouts of the child and parent screens
- Redesigned the create chore screen and the chore details view for parents
- Crrated Sweepy, the ChorePal mascot
- Updated the child and parent reward screens and added the add reward route
- Built the reward hand-out list and reward history (database and UI)
- Worked on the AI note/comment feature
- Updated the README to better match the tech stack and app images**Team Contributions**

**Rue Desta**

My contributions to ChorePal focused on frontend development and UI design, with an emphasis on creating a clear and consistent experience for parents and children. Our team used React Native to develop the mobile application, and I contributed to the frontend screens, layout, navigation, and visual organization. I worked on how users move between screens and interact with features such as chore assignments, photo submissions, AI feedback, parent approval, and rewards. This included organizing information so users could understand their available actions and follow the chore completion process.

I also used Figma extensively to plan and refine the interface. I created screen layouts, organized design elements, and connected screens into an interactive prototype that demonstrated the parent and child workflows. Figma helped me explore different screen arrangements, maintain consistent colors and typography, and identify areas where navigation could be improved. I used the prototype to communicate design ideas with teammates, gather feedback, and support our project demonstration.

In addition to frontend and design work, I contributed to project documentation by helping write, review, and organize sections of our deliverables. I helped explain the application’s features and user workflows so the documentation clearly reflected our design and intended functionality. Throughout the project, I communicated progress consistently and collaborated with teammates to keep the interface and documentation aligned with ChorePal’s requirements.

**Mario Nolasco-Cortez**

**Abdulazeez Maiyegun**

- Set up the project: the Expo app foundation and the Supabase client
- Built family code generation for parent signup and the child join flow
- Improved login and set up the parent and child layouts with navigation and routing
- Added the create chore feature
- Organized the project into the Application/Frontend, Backend and AI folders
- Built the first AI chore verification function and the photo upload process
- Built the chore submission flow (camera capture, photo upload, AI check) and the chores list
- Security hardening:
  - Locked down chore and reward writes so users can only change what their role allows
  - Locked down user profile writes (children could change their own balance, role or household)
  - Made the S3 photo bucket private with short-lived signed upload/view links and server-chosen file names
  - Upload checks for photo type and size, and blocked children from overwriting AI results
  - Removed raw error messages from edge function responses and added a CORS allow-list
  - Edge function `update-profile` for parents (current password required to change email or phone, email notification on change)
  - Kept `users.email` in sync with the login email
  - Removed old photo key formats and enforced the new format in the database
  - Children-only household joining, private child logins, a secure child password reset code, and database checks on usernames and reward amounts
  - Database rules for unique usernames and other table rules
  - Defended AI verification against text written in photos (prompt injection)
- Moved the database to tracked migrations with a baseline of the live schema
- Wrote the user manual and maintenance manual
- Wrote the critical test cases, test results (with screenshots) and the security review

**Fritzgerald Diabe**

- Designed the `family_id` household model (replacing a single account owner) and built the create-household / join-household flow with a shareable secret code
- Security hardening:
  - Fixed an RLS leak where looking up a household by its secret code required reading the entire `users` table
  - Added RLS policies for `rewards`/`transactions` and removed redundant duplicate policies
  - Opened up chore and `chore_analysis` visibility so any parent in a household, not just the one who created a chore, can see and manage it, with matching RLS
- Authentication:
  - Replaced system alerts with inline error messages and added submit validation (email format, password length) on login/signup
  - Built username-based login for children (synthesized internal email, `find_email_by_username` RPC), including a backfill migration for existing accounts
  - Let users choose and validate their own username at signup, rejecting duplicates
  - Added a forgot-password flow for both parents and children, routing child recovery emails to their parent's real inbox
- Chores:
  - Built out the chores tabs and let parents edit/delete chores they created (scoped to due date and reward) with matching RLS
  - Added chore checklist persistence and display, optional rejection notes, and a web fallback for the due-date picker
  - Fixed several correctness bugs: a UUID passed into a bigint `chores.id` column, an inverted status check that trapped the child's photo-capture flow, and a missing `description` column breaking chore creation
- AI verification: replaced AWS Rekognition with Claude vision for before/after chore verification, and required explicit reasoning in the AI's verdict to reduce false positives
- Parent dashboard: replaced a static placeholder "requests" card with the household's real reward/chore activity, fixed a missing `created_at` default that caused bogus dates, and replaced 1-second polling with a realtime Supabase subscription
- Navigation/UI: resolved a recurring back-button bug (overlap, vanishing icon, Android alert dismissal, stale navigation stack after logout) across several iterations, and fixed FAB placement, outline-button sizing, and a web `Share` crash
- Infrastructure: aligned Expo, Expo Router, and React Native to their SDK 58 expected patch versions and fixed the routes that broke as a result
- Testing: added the project's first Jest/RNTL test suite, then extended coverage to the full auth flow and reward creation

**Mark Oluoni**

- AI chore verification:
  - Reworked the `verify-with-ai` edge function so photo checks match more reliably. Rekognition rarely returns the exact category name, so I added `CATEGORY_KEYWORDS`, a keyword list for each chore category (Dishware, Plant, Clothing, Bed, Animal, Waste Container).
  - Matching now also checks each label's aliases and parent categories, and uses whole-word matching so that "can" matches "trash can" but not "candle".
  - Tuned detection to return up to 25 labels at 70% minimum confidence (previously 10 labels at 85%).
  - Made the AI feedback clearer: it names the object it matched, or lists what it saw when nothing matched.
- Rewards system:
  - Wrote the rewards database migration (`20261006000000_rewards.sql`), including the `approve_chore`, `reject_chore` and `redeem_reward` functions and their permissions.
  - Built the rewards screens for parents (`(parent)/rewards.tsx`) and children (`(child)/rewards.tsx`).
- Added the `household-code` component, which shows the family's join code on the parent dashboard and account screen
- Built the child Chores tab to show the chores assigned to that child
- Made the app run on web: the Supabase client no longer crashes during server pre-rendering, and I adjusted the login page layout for the browser
- Database and setup:
  - Added the missing `display_name` and `due_date` columns to the schema, with a migration.
  - Cleaned up the create-chore form by removing the unused description field.
