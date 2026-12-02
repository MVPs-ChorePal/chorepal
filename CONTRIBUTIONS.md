# Contributions

## Mark Oluoni

### AI chore verification
- Reworked the `verify-with-ai` edge function so photo checks match more reliably. Rekognition rarely returns the exact category name, so I added `CATEGORY_KEYWORDS`, a keyword list for each chore category (Dishware, Plant, Clothing, Bed, Animal, Waste Container).
- Matching now also checks each label's aliases and parent categories, and uses whole-word matching so that "can" matches "trash can" but not "candle".
- Tuned detection to return up to 25 labels at 70% minimum confidence (previously 10 labels at 85%).
- Made the AI feedback clearer: it names the object it matched, or lists what it saw when nothing matched.

### Rewards system
- Wrote the rewards database migration (`20261006000000_rewards.sql`), including the `approve_chore`, `reject_chore` and `redeem_reward` functions and their permissions.
- Built the rewards screens for parents (`(parent)/rewards.tsx`) and children (`(child)/rewards.tsx`).

### Household code
- Added the `household-code` component, which shows the family's join code on the parent dashboard and account screen.

### Child chores
- Built the child Chores tab to show the chores assigned to that child.

### Web support
- Made the app run on web. The Supabase client no longer crashes during server pre-rendering, and I adjusted the login page layout for the browser.

### Database and setup
- Added the missing `display_name` and `due_date` columns to the schema, with a migration.
- Set up the Supabase environment configuration for the frontend.
- Cleaned up the create-chore form by removing the unused description field.
