# ChorePal Critical Test Cases

**As of:** 2026-11-28

These 21 test cases cover the flows ChorePal can't work without: accounts, the chore and AI photo check, rewards, and the parent's profile. Each one can be run on a phone in Expo Go and has a screenshot to prove it. Every case is also covered by automated tests (see [test-results.md](../Test%20Results/test-results.md)).

Screenshots are in [`Testing/Test Results/screenshots/`](../Test%20Results/screenshots/), and each case links its own.

**Before you start:** have one parent account with at least one child in its household, and one fresh email address for the signup test.

## Accounts

| ID | Test case | Steps | Expected result | Screenshot | Automated test | Result |
| --- | --- | --- | --- | --- | --- | --- |
| TC-01 | Parent sign up | 1. Open the app, tap Sign up<br>2. Tap "I'm a grown-up"<br>3. Enter name, username, email, password<br>4. Tap "Create family account" | Parent home opens; Account shows a 7-character household code | [Signup form](../Test%20Results/screenshots/TC-01a_parent_signup_form.PNG)<br>[Household code](../Test%20Results/screenshots/TC-01b_household_code.PNG) | `signup.test.tsx`, backend R, W | Pass |
| TC-02 | Child sign up (no email) | 1. Sign up, tap "I'm a child"<br>2. Enter name, username, password<br>3. Tap "Sign up" | No email field is shown; the join-household screen opens | [Child signup form](../Test%20Results/screenshots/TC02_child_signup_form.PNG) | `signup.test.tsx`, backend W7 | Pass |
| TC-03 | Child joins a household | 1. On the join screen, enter the parent's household code<br>2. Tap "Join my household" | "welcome to the family!", then the child home opens | [Valid code](../Test%20Results/screenshots/TC-03_valid_household_code.PNG) | `joinHousehold.test.tsx`, backend R7 | Pass |
| TC-04 | Wrong household code | 1. Enter a made-up 7-character code<br>2. Tap "Join my household" | "invalid code. check with your parent."; the child stays on the join screen | [Wrong code](../Test%20Results/screenshots/TC-04_wrong_household_code.PNG) | `joinHousehold.test.tsx`, backend R6 | Pass |
| TC-05 | Username with symbols refused | 1. Sign up as a child with the username `kid@home`<br>2. Tap "Sign up" | Message that usernames are 3–30 letters, numbers, `.` `_` or `-`; no account is made | [Username refused](../Test%20Results/screenshots/TC-05_username_with_symbols.PNG) | `signup.test.tsx`, backend W8 | Pass |
| TC-06 | Parent login | 1. Log in, tap "I'm a grown-up"<br>2. Enter email and password, tap login | Parent home opens | [Parent login](../Test%20Results/screenshots/TC-06_parent_login.PNG) | `login.test.tsx` | Pass |
| TC-07 | Child login by username | 1. Log in, tap "I'm a child"<br>2. Enter username and password (no email), tap login | Child home opens | [Child login](../Test%20Results/screenshots/TC-07_child_login.PNG) | `login.test.tsx`, backend W19 | Pass |
| TC-08 | Wrong password | 1. Log in as a child with a wrong password | "invalid username or password"; nothing opens | [Invalid credentials](../Test%20Results/screenshots/TC-08_invalid_credentials.PNG) | `login.test.tsx` | Pass |
| TC-09 | Parent forgot password | 1. Tap "Forgot password?", "I'm a grown-up"<br>2. Enter email, tap "Send reset code"<br>3. Enter the emailed code and a new password, tap "Reset password" | Code arrives by email; the parent is logged in with the new password | [Reset screen](../Test%20Results/screenshots/TC-09_parent_forget_password.PNG) | `forgotPassword.test.tsx` | Pass |
| TC-10 | Child forgot password (code goes to the parent) | 1. Tap "Forgot password?", "I'm a child"<br>2. Enter the username, tap "Send reset code"<br>3. Open the parent's inbox, copy the code<br>4. Enter it and a new password, tap "Reset password" | The email goes to the parent and names the child; the child is logged in with the new password | [Reset screen](../Test%20Results/screenshots/TC-10_child_forget_password.PNG) | `forgotPassword.test.tsx`, backend W10–W21 | Pass |

## Chores and the AI photo check

| ID | Test case | Steps | Expected result | Screenshot | Automated test | Result |
| --- | --- | --- | --- | --- | --- | --- |
| TC-11 | Parent creates a chore | 1. Parent home, tap "+ New chore"<br>2. Fill in title, steps, due date, reward, child<br>3. Tap "Submit" | The chore shows on the child's chore list | [Creating the chore](../Test%20Results/screenshots/TC-11a_creating_chore.PNG)<br>[Chore on the child's list](../Test%20Results/screenshots/TC-11b_chore_appearing.PNG) | `createChore.test.tsx`, `choresList.test.tsx` | Pass |
| TC-12 | Child takes the before photo | 1. Child opens the chore<br>2. Take a photo of the mess and submit it | The chore moves to Pending and shows its steps | [Before photo submitted](../Test%20Results/screenshots/TC-12_before_photo_submitted.PNG) | `choreDetail.test.tsx`, backend E1–E3 | Pass |
| TC-13 | AI passes a finished chore | 1. Do the chore<br>2. Take the after photo and submit it | Kid-friendly congratulations; the chore waits for the parent's OK | [AI approves](../Test%20Results/screenshots/TC-13_ai_approves.PNG) | backend E7–E8 (verified by hand) | Pass |
| TC-14 | AI rejects an unfinished chore | 1. Submit an after photo of the same mess (or the same photo again) | Feedback on what still needs doing; the chore stays Pending | [AI rejects](../Test%20Results/screenshots/TC-14_ai_rejects.PNG) | backend F2–F3 (verified by hand) | Pass |
| TC-15 | Parent approves | 1. Parent home, open the chore under "Needs your OK"<br>2. Check the before/after photos and the AI's verdict<br>3. Tap "Approve" | The chore is approved and the child's coin balance goes up by its reward | [Parent review](../Test%20Results/screenshots/TC-15_parent_review.PNG) | `choreReview.test.tsx`, backend E15 | Pass |
| TC-16 | Parent asks to redo | 1. Open a chore waiting for approval<br>2. Tap "Ask to redo", write a note, tap "Send back" | The chore goes back to the child, who sees the note on the camera screen | None | `choreReview.test.tsx` | Pass |

## Rewards

| ID | Test case | Steps | Expected result | Screenshot | Automated test | Result |
| --- | --- | --- | --- | --- | --- | --- |
| TC-17 | Parent adds a reward | 1. Parent Rewards, tap "+ Add a reward"<br>2. Enter title and coin price, tap "Submit" | The reward shows in the child's reward shop | [Adding a reward](../Test%20Results/screenshots/TC-17_adding_reward.PNG) | `createReward.test.tsx`, `rewards.test.tsx` | Pass |
| TC-18 | Child redeems a reward | 1. Child reward shop, redeem a reward they can afford | "redeemed!"; the balance drops by the price; the parent sees it under "To hand out" | [Child redeems](../Test%20Results/screenshots/TC-18a_child_redeems.PNG)<br>[Parent's "To hand out" list](../Test%20Results/screenshots/TC-18b_parent_hand_out_list.PNG) | `child/rewards.test.tsx`, backend E18 | Pass |
| TC-19 | Parent marks a reward given | 1. Parent Rewards, under "To hand out" tap "Mark given" | The reward shows as Given for the parent and the child | [Marked given](../Test%20Results/screenshots/TC-19_marked_given.PNG) | `parent/rewards.test.tsx`, backend E21–E22 | Pass |

## Parent profile

| ID | Test case | Steps | Expected result | Screenshot | Automated test | Result |
| --- | --- | --- | --- | --- | --- | --- |
| TC-20 | Parent changes name, email or phone | 1. Account, Edit profile<br>2. Change the name, email or phone (type a phone as `3475551234`)<br>3. Enter the current password if the email or phone changed, tap "Save changes" | "Saved" pop-up only after the change is stored, saying what changed; a notice email is sent (to the old and new address for an email change) | [Profile saved](../Test%20Results/screenshots/TC-20_profile_saved.PNG) | `editProfile.test.tsx`, backend P | Pass |
| TC-21 | Wrong password on profile change | 1. Change the email, enter a wrong current password, tap "Save changes" | "current password is incorrect"; nothing changes | [Wrong current password](../Test%20Results/screenshots/TC-21_wrong_current_password.PNG) | backend P | Pass |
