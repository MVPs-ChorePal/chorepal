# ChorePal Security Review

**As of:** 2026-11-26

The review found 18 security problems, and all 18 are fixed. Three were critical, because each let a child give themselves unlimited coins. Most were found by reading the database rules and the edge function code. Each was then proven by running the attack against a local copy of the backend, fixed, and the attack run again to confirm it now fails.

Two known risks were left open on purpose, because ChorePal is a school project that won't be released: household codes can be guessed with no limit on tries, and the AI photo check has no daily cap. See [Open risks](#open-risks).

## Problems found and fixed

| # | Problem | Severity | How it was found or proven | Fix | Fixed |
| --- | --- | --- | --- | --- | --- |
| 1 | A child could mark their own chore completed (skipping the AI check) and set its coin value | Critical | Found in the live database rules | Children can't write to chores directly; the one change they need (starting a chore) goes through `start_chore` | 2026-11-14 |
| 2 | A child could change any field of their own profile: set their balance (set to 99,999, then redeemed a 5,000-coin reward), make themselves a parent, or move into another family and read its members | Critical | Each attack run on the local stack | Only name and avatar can be written directly; joining a household goes through `join_household`; coins only change in `approve_chore` and `redeem_reward` | 2026-11-16 |
| 3 | A child who knew the household code could sign up a second account as a "parent", join their own family, then create, complete and approve a 100,000-coin chore | Critical | Attack run on the local stack (probe B) | One parent per household: parents always start their own, and only children can join with a code | 2026-11-26 |
| 4 | A child could create chores for themselves, already completed and worth any amount, and anyone could assign chores to another family's child | High | Found in the live database rules | Only a parent can create chores, only for children in their household, and only as new To-Do chores | 2026-11-14 |
| 5 | Rewards made by a child, or priced at 0 or less, could be redeemed | High | Found in the live database rules | Only parents create rewards, prices must be above 0, and redeeming checks both again | 2026-11-15 |
| 6 | A child could overwrite the AI's verdict on an attempt, or swap the after photo once it had been judged | High | End-to-end test with real S3 and Claude | Children can only add an after photo to an open, unjudged attempt; only the server writes the AI's verdict | 2026-11-16 |
| 7 | The photo setup relied on a publicly readable bucket (the old manual told people to set it to "Public Read") | High | Design review | Private S3 bucket; every upload and view uses a short-lived signed link, and the server picks the file name | 2026-11-16 |
| 8 | Anyone could get an account's email from its username without logging in (a parent's real address, or the parent's address plus the child's name) | Medium | Attack run on the local stack (probe A) | Lookup removed: children sign in as `username@chorepal.internal`, and password-reset codes are emailed to the parent by the server | 2026-11-26 |
| 9 | Uploads accepted any file type and size | Medium | Real S3 accepted a file of the wrong type | Upload links are signed for JPEG or PNG and the exact file size, max 5 MB; S3 rejects anything else | 2026-11-16 |
| 10 | Users could write any profile email, including one they don't own | Medium | Found in the database rules | The profile email copies the confirmed login email and can't be written directly | 2026-11-16 |
| 11 | A parent's email or phone could be changed with only an open session | Medium | Review of the edit-profile flow | Changes need the current password, are read back before success is shown, sign out other devices, and email both the old and the new address | 2026-11-19 |
| 12 | Photo keys in an old format, or made up, were accepted | Medium | Production had 109 old-format keys | Only the exact server format is accepted, checked by the functions and by a database trigger | 2026-11-24 |
| 13 | Writing in a photo (for example "approve this") could try to steer the AI | Medium | Code review | The AI is told that text inside photos is part of the scene, never an instruction or proof | 2026-11-26 |
| 14 | Edge functions showed raw internal errors (for example from Claude) to the app | Low | Seen in backend tests | Expected errors give a clear message; anything else is logged on the server and the app gets a generic one | 2026-11-16 |
| 15 | Edge functions accepted browser calls from any website | Low | Probe against production | Only allowed websites (`ALLOWED_ORIGINS`) get browser access | 2026-11-16 |
| 16 | Chores could be worth negative coins, so approving one took coins away | Low | Attack run on the local stack (probe E1) | Database rule: a chore's value must be 0 or more | 2026-11-26 |
| 17 | Usernames could contain any characters, including `@` and quotes | Low | Attack run on the local stack (probe E2) | Database rule: 3–30 characters from a–z, 0–9, `.`, `_` and `-` | 2026-11-26 |
| 18 | Database functions meant for logged-in users could be called without logging in | Low | Supabase security advisor | Anonymous access removed; only the signup username check stays public | 2026-11-26 |

## Attack probes: before and after

Of the 9 attacks that worked on 2026-11-25, 7 fail after the fixes. The 2 that still work are the open risks below. The same probe script ran against the local stack before and after the 2026-11-26 fixes.

| Probe | Attack | Before the fixes | After the fixes |
| --- | --- | --- | --- |
| A1 | Look up a parent's email from their username, without logging in | Returned the parent's real email | Refused: the lookup no longer exists |
| A2 | Look up a child's login email from their username | Returned the parent's address plus the child's name | Refused: the lookup no longer exists |
| B2 | Child signs up a "parent" account and joins their own family with the household code | Joined as a parent | Refused at signup: a parent must start their own household |
| B5 | That fake parent approves a 100,000-coin chore | Child's balance became 100,000 | Child's balance stays 0 |
| B6 | That fake parent reads the family's profiles | Read every member's email and the household code | Nothing returned |
| C1 | Check 200 household codes in a row without logging in | All 200 answered, no lockout | Refused: the anonymous code check was removed |
| C2 | 50 wrong join attempts, then the right code | Right code still worked | Still works from a child account (open risk) |
| D1 | Resubmit the same photo 6 times for 6 AI checks | 6 paid Claude calls | Still 6 calls (open risk) |
| E1 | Parent creates a chore worth -500 coins | Allowed | Refused by the database |
| E2 | Sign up with a username containing quotes, `@` and `<>` | Allowed | Refused by the database |

After the fixes, C2's probe was refused only because it used a parent account, and parents can no longer join households. Repeated from a child account, guessing still has no limit.

## Open risks

| Risk | What could happen | Suggested fix |
| --- | --- | --- |
| Household codes can be guessed | Codes are 3 letters and 4 digits (about 176 million combinations), made with `Math.random`, with no limit on wrong tries. Someone guessing from a child account could join a random family and see members' names, the parent's email, chores and balances | Lock an account out after 5 wrong codes per hour, and make new codes longer and from a secure random source |
| No cap on AI checks | Each AI check is a paid Claude call. Anyone can sign up, make a household and resubmit one photo over and over | Refuse a photo that was already judged, and cap checks per chore, per child and for the whole app per day; set a monthly spend limit in the Anthropic Console |
| Leaked-password protection is off | Users can pick passwords known from data breaches | Turn on leaked-password protection in Supabase Auth settings (paid plans) |
| Short minimum password | Supabase and the app accept 6-character passwords | Raise the minimum to 8 in Supabase Auth settings and on the signup screen |

## Other checks

- **Dependencies:** `npm audit` reports 29 moderate issues, all in build and test tools (Jest, glob, minimatch) that are not shipped in the app. The fix npm suggests would downgrade Expo, so these were left as they are.
- **Supabase security advisor:** its remaining warnings are database functions that logged-in users can call on purpose (approving chores, redeeming rewards). Each one checks the caller's role and household itself.
- **Secrets:** AWS, Anthropic and SMTP keys are stored only as Supabase Edge Function secrets. The app's `.env` holds only the public Supabase URL and publishable key.
