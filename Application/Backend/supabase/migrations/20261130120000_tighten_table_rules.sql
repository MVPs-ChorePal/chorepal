-- Tighten table rules that were only enforced by the app or by policies.
--
-- Checked against production first (read-only, 2026-11-30): every rule below
-- already holds for the existing rows, except one username shared by a
-- parent and a child, and missing created_at values. Both are fixed here
-- before the rules are added.

-- 1. Usernames are unique -------------------------------------------------
-- A child's login address is <username>@chorepal.internal, so a child keeps
-- its username. A parent who shares it with someone else gets a suffix
-- instead (parents log in with their email, so nothing breaks for them).
DO $$
DECLARE
  r RECORD;
  v_new TEXT;
BEGIN
  FOR r IN
    SELECT u.id, u.username
    FROM public.users u
    WHERE u.role = 'parent'
      AND EXISTS (SELECT 1 FROM public.users o WHERE o.username = u.username AND o.id <> u.id)
  LOOP
    LOOP
      v_new := left(r.username, 25) || '-' || substr(md5(random()::text), 1, 4);
      EXIT WHEN NOT EXISTS (SELECT 1 FROM public.users WHERE username = v_new);
    END LOOP;
    UPDATE public.users SET username = v_new WHERE id = r.id;
    RAISE NOTICE 'renamed parent username % to %', r.username, v_new;
  END LOOP;
END;
$$;

-- the check_username trigger already keeps usernames lowercase, so a plain
-- unique constraint is case-insensitive in practice
ALTER TABLE public.users ADD CONSTRAINT users_username_key UNIQUE (username);
ALTER TABLE public.users ALTER COLUMN username SET NOT NULL;

-- 2. Roles, balances and dates on users -----------------------------------
ALTER TABLE public.users ALTER COLUMN role SET NOT NULL;
ALTER TABLE public.users ADD CONSTRAINT users_role_valid CHECK (role IN ('parent', 'child'));

UPDATE public.users SET current_balance = 0 WHERE current_balance IS NULL;
ALTER TABLE public.users ALTER COLUMN current_balance SET NOT NULL;
ALTER TABLE public.users ADD CONSTRAINT users_balance_not_negative CHECK (current_balance >= 0);

-- profiles were made right after their login, so the login's date is the
-- best record of when the account was created
UPDATE public.users u SET created_at = a.created_at
FROM auth.users a
WHERE a.id = u.id AND u.created_at IS NULL;
UPDATE public.users SET created_at = now() WHERE created_at IS NULL;
ALTER TABLE public.users ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.users ALTER COLUMN created_at SET NOT NULL;

-- 3. Chores ---------------------------------------------------------------
ALTER TABLE public.chores ALTER COLUMN title SET NOT NULL;
ALTER TABLE public.chores ADD CONSTRAINT chores_title_not_blank CHECK (btrim(title) <> '');

ALTER TABLE public.chores ALTER COLUMN status SET NOT NULL;
ALTER TABLE public.chores ADD CONSTRAINT chores_status_valid
  CHECK (status IN ('todo', 'pending', 'completed', 'approved'));

ALTER TABLE public.chores ALTER COLUMN created_by SET NOT NULL;
ALTER TABLE public.chores ALTER COLUMN assigned_to SET NOT NULL;
ALTER TABLE public.chores ALTER COLUMN reward_amount SET NOT NULL;
ALTER TABLE public.chores ALTER COLUMN ai_verified SET NOT NULL;

-- 2 old chores have no date; their earliest known timestamp, else now
UPDATE public.chores
SET created_at = COALESCE(LEAST(submitted_at, approved_at), now())
WHERE created_at IS NULL;
ALTER TABLE public.chores ALTER COLUMN created_at SET DEFAULT now();
ALTER TABLE public.chores ALTER COLUMN created_at SET NOT NULL;

-- 4. Chore attempts -------------------------------------------------------
ALTER TABLE public.chore_analysis ALTER COLUMN chore_id SET NOT NULL;

-- 5. Rewards --------------------------------------------------------------
-- the price rule was added NOT VALID (old rows unchecked); every row passes
-- now, so it can cover the whole table
ALTER TABLE public.rewards VALIDATE CONSTRAINT rewards_point_cost_positive;
ALTER TABLE public.rewards ALTER COLUMN point_cost SET NOT NULL;
ALTER TABLE public.rewards ADD CONSTRAINT rewards_title_not_blank CHECK (btrim(title) <> '');

-- 6. Coin ledger ----------------------------------------------------------
ALTER TABLE public.transactions ALTER COLUMN type SET NOT NULL;
ALTER TABLE public.transactions ADD CONSTRAINT transactions_type_valid CHECK (type IN ('credit', 'debit'));
ALTER TABLE public.transactions ALTER COLUMN amount SET NOT NULL;
