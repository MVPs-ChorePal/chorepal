# ChorePal User Manual

**Version:** 2.0
**Team:** MVPs
**Date:** 11/30/2026

---

## 1. Welcome to ChorePal

ChorePal turns household chores into a game your kids want to play. Parents set up chores and rewards. Kids do the chores, take a photo before and after, and earn coins they can spend in their own reward shop.

What makes ChorePal different is the **photo check**. When your child says a chore is done, ChorePal's AI compares their before and after photos to see if the job was really finished. If something was missed, it tells your child, kindly, what still needs doing. Once the photos pass, you get the final say: approve the chore and the coins are paid, or ask your child to redo it.

This manual is for **parents** and **kids**. It explains how to set up your family, how to use each part of the app, and what to do if something goes wrong.

| If you are a... | Start with |
| --- | --- |
| Parent setting up ChorePal for the first time | [Section 3](#3-getting-the-app) and [Section 4](#4-setting-up-your-family) |
| Kid whose parent already has ChorePal | [Section 4.2](#42-adding-your-kids) |
| Parent who's already set up | [Section 6](#6-for-parents) |
| Kid who's already set up | [Section 7](#7-for-kids) |

---

## 2. What You Need

- **A smartphone** (iPhone or Android) with a working **camera**. Kids need a camera for chore photos.
- **An internet connection** (Wi-Fi or mobile data).
- **An email address**, for the parent only. Kids don't need one.

Each family has **one parent account**. Each kid gets their own account, on their own phone or on a shared family phone.

---

## 3. Getting the App

1. Open the **App Store** (iPhone) or **Google Play** (Android).
2. Search for **ChorePal**.
3. Tap **Get** or **Install**.
4. Open ChorePal from your home screen.

The first time a kid takes a chore photo, the phone asks if ChorePal may use the camera. Tap **Allow**.

---

## 4. Setting Up Your Family

Setting up takes two steps: the parent creates the family, then each kid joins it with a **household code**.

### 4.1 Creating your family (parent)

1. Open ChorePal. On the **Welcome Back!** screen, tap **New here? Sign up**.
2. Tap **I'm a grown-up**.
3. Enter your name, a username, your email address and a password.
4. Tap **Create family account**.

Your family is created and your home screen opens.

5. Tap the **Account** tab (the person icon at the bottom right). Your **household code** is shown here, for example `ABC1234`. Your kids need this code to join your family.

<img src="../Testing/Test%20Results/screenshots/TC-01a_parent_signup_form.PNG" width="220" alt="Parent sign up form"> <img src="../Testing/Test%20Results/screenshots/TC-01b_household_code.PNG" width="220" alt="Household code on the Account screen">

*Left: the parent sign up form. Right: the household code on the Account screen.*

> Keep your household code private. Anyone with the code can join your family as a kid. Only share it with your own children.

### 4.2 Adding your kids

Each kid makes their own account. Kids **don't use an email address**. They log in with a username and password.

1. On the kid's phone, open ChorePal and tap **New here? Sign up**.
2. Tap **I'm a child**.
3. Enter the kid's name, a username and a password.
   - Usernames can be 3 to 30 characters long and use letters, numbers, dots (`.`), dashes (`-`) and underscores (`_`). No spaces or other symbols.
4. Tap **Sign up**.
5. On the **Join your household** screen, type the household code from the parent's Account screen.
6. Tap **Join my household**.

You'll see "welcome to the family!" and the kid's home screen opens. The kid now shows up under **My kids** on the parent's Account screen.

<img src="../Testing/Test%20Results/screenshots/TC02_child_signup_form.PNG" width="220" alt="Kid sign up form"> <img src="../Testing/Test%20Results/screenshots/TC-03_valid_household_code.PNG" width="220" alt="Joining a household with the code">

*Left: the kid's sign up form (no email needed). Right: joining the family with the household code.*

If you see "invalid code. check with your parent.", the code was typed wrong. Check it on the parent's Account screen and try again.

> Write down your kid's username and password somewhere safe. If they forget their password, the reset code is sent to **your** email (see [Section 5.2](#52-forgot-your-password)).

---

## 5. Logging In and Out

### 5.1 Logging in

ChorePal opens on the **Welcome Back!** login screen.

**Parents:**
1. Tap **I'm a grown-up**.
2. Enter your email and password, then tap **login**.

**Kids:**
1. Tap **I'm a child**.
2. Enter your username and password, then tap **login**.

<img src="../Testing/Test%20Results/screenshots/TC-06_parent_login.PNG" width="220" alt="Parent login"> <img src="../Testing/Test%20Results/screenshots/TC-07_child_login.PNG" width="220" alt="Kid login">

*Left: parent login with email. Right: kid login with username.*

ChorePal keeps you logged in, so next time it opens straight to your home screen.

### 5.2 Forgot your password?

**Parents:**
1. On the login screen, tap **Forgot password?**, then **I'm a grown-up**.
2. Enter your email and tap **Send reset code**.
3. Check your email for a 6-digit code.
4. Type the code and a new password, then tap **Reset password**.

**Kids:**
1. On the login screen, tap **Forgot password?**, then **I'm a child**.
2. Enter your username and tap **Send reset code**.
3. The code is sent to **your parent's email**. Ask your parent for it.
4. Type the code and a new password, then tap **Reset password**.

<img src="../Testing/Test%20Results/screenshots/TC-09_parent_forget_password.PNG" width="220" alt="Parent password reset"> <img src="../Testing/Test%20Results/screenshots/TC-10_child_forget_password.PNG" width="220" alt="Kid password reset">

*Left: a parent's code goes to their own email. Right: a kid's code goes to their parent.*

No code? Check your spam folder, wait a minute, then tap **Try again**.

### 5.3 Changing your password

Go to the **Account** tab and tap **Change password**. It works the same way as a forgotten password: a code is emailed (to the parent, for both parent and kid accounts), and you choose a new password.

### 5.4 Logging out

Go to the **Account** tab and tap **Log out**.

---

## 6. For Parents

Your app has four tabs at the bottom: **Home**, **Chores**, **Rewards** and **Account**.

- **Home** shows what's due today and anything that **Needs your OK**.
- **Chores** lists every chore, today's and upcoming.
- **Rewards** is where you set up the reward shop and hand out rewards.
- **Account** shows your household code, your kids, and your profile settings.

### 6.1 Creating a chore

1. On the Home screen, tap **+ New chore**.
2. Fill in the chore:
   - **Create a new chore:** what needs doing, for example "Unload the dishwasher".
   - **Category:** clean, kitchen, outdoor or other.
   - **Steps:** a short checklist your kid will see. Tap **+ Add a step** for each one, for example "Put the plates away". Optional, but it helps.
   - **Who's doing it?** pick one kid, or **All** to give each of your kids their own copy.
   - **When?** the due date.
   - **Coins:** how many coins the chore is worth.
3. Tap **Submit**.

The chore appears on your kid's chore list right away.

<img src="../Testing/Test%20Results/screenshots/TC-11a_creating_chore.PNG" width="220" alt="Creating a chore"> <img src="../Testing/Test%20Results/screenshots/TC-11b_chore_appearing.PNG" width="220" alt="The chore on the kid's list">

*Left: creating a chore. Right: the chore on the kid's list.*

> **Tip:** Be specific in the title. The photo check uses the title to decide what to look for, so "Clear the toys off the bedroom floor" works better than "Bedroom".

### 6.2 Changing or deleting a chore

Open the chore and tap **Edit chore** to change its due date or coins, or **Delete chore** to remove it. To change anything else, delete the chore and create a new one. You can do this until your kid sends in their finished photo. After that, the chore can only be approved or sent back.

### 6.3 Checking a finished chore

When your kid finishes a chore and the photo check passes, it appears under **Needs your OK** on your Home screen.

1. Tap the chore.
2. Look at the photos. Tap **Before** and **After** to switch between them.
3. Read the **AI check** note, which says what changed.
4. Choose one:
   - **Approve:** the chore is done and your kid gets the coins straight away.
   - **Ask to redo:** write a short note about what to fix (optional), then tap **Send back**. Your kid sees your note and can try again.

<img src="../Testing/Test%20Results/screenshots/TC-15_parent_review.PNG" width="220" alt="Reviewing a chore">

*Reviewing a chore: the before/after photos, the AI check and the Approve button.*

### 6.4 Setting up rewards

Rewards are what your kids can buy with their coins, for example "Extra screen time" or "Pick dinner tonight".

1. Go to the **Rewards** tab and tap **+ Add a reward**.
2. Enter a title and a coin price.
3. Tap **Submit**.

The reward shows up in your kids' reward shop. To remove a reward, open it and tap **Delete reward**. Rewards your kids have already bought stay in their history.

<img src="../Testing/Test%20Results/screenshots/TC-17_adding_reward.PNG" width="220" alt="Adding a reward">

### 6.5 Handing out rewards

When a kid buys a reward, it appears on your **Rewards** tab under **To hand out**. Once you've given it to them, tap **Mark given**.

<img src="../Testing/Test%20Results/screenshots/TC-18b_parent_hand_out_list.PNG" width="220" alt="Rewards to hand out"> <img src="../Testing/Test%20Results/screenshots/TC-19_marked_given.PNG" width="220" alt="A reward marked as given">

*Left: a reward waiting to be handed out. Right: after tapping Mark given.*

### 6.6 Your profile

Go to **Account**, then **Edit profile** to change your name, email or phone number.

- To change your **email or phone**, also enter your **current password**. This protects your account if someone else picks up your phone.
- Tap **Save changes**. ChorePal emails you a notice about the change. If you change your email, the notice goes to both the old and the new address.
- Changing your email or phone logs you out on your other devices.

<img src="../Testing/Test%20Results/screenshots/TC-20_profile_saved.PNG" width="220" alt="Profile saved"> <img src="../Testing/Test%20Results/screenshots/TC-21_wrong_current_password.PNG" width="220" alt="Wrong current password">

*Left: a saved change. Right: the current password was wrong, so nothing was changed.*

---

## 7. For Kids

Your app has four tabs at the bottom: **Home**, **Chores**, **Rewards** and **Account**. Your coins are shown at the top.

### 7.1 Doing a chore

Every chore has two photos: one **before** you start and one **after** you finish.

**Step 1: the before photo**
1. Tap a chore on your Home or Chores screen.
2. Read the steps so you know what to do.
3. Tap the camera button and take a photo of how it looks now (the mess!).
4. Tap **Get started!**

<img src="../Testing/Test%20Results/screenshots/TC-12_before_photo_submitted.PNG" width="220" alt="Before photo submitted">

**Step 2: do the chore!**

**Step 3: the after photo**
1. Open the chore again.
2. Take a photo of the **same spot** now that it's done.
3. Tap **I finished!**

ChorePal checks your photos. This takes a few seconds.

- **It looks done!** You'll see a congratulations message. Your parent checks it next, and when they say OK, your coins are added. Tap **Collect my coins!**
- **Not quite yet:** ChorePal tells you what still needs doing, for example "There are still a few plates in the sink." Finish the job and take a new after photo.

<img src="../Testing/Test%20Results/screenshots/TC-13_ai_approves.PNG" width="220" alt="The photo check passed"> <img src="../Testing/Test%20Results/screenshots/TC-14_ai_rejects.PNG" width="220" alt="The photo check asks to try again">

*Left: the photo check says it's done. Right: the photo check says something still needs doing.*

> **Tips for a good photo:**
> - Take the before and after photos from the **same place**, so they're easy to compare.
> - Make sure the room is **bright** and the chore fills most of the picture.
> - Use a new photo each time. Reusing an old photo, or a photo of a note that says "done", won't pass.

If your parent taps **Ask to redo**, the chore comes back to you with their note. Fix what they asked and take a new after photo.

### 7.2 Spending your coins

1. Go to the **Rewards** tab to see your reward shop.
2. Tap a reward you have enough coins for.
3. You'll see "redeemed!" and the coins come off your balance.
4. Your parent gets a message to hand it to you.

<img src="../Testing/Test%20Results/screenshots/TC-18a_child_redeems.PNG" width="220" alt="Redeeming a reward">

If you don't have enough coins yet, the shop shows how many more you need.

---

## 8. Your Family's Privacy

- **Only your family sees your family.** Chores, photos, coins and rewards are only visible to members of your household.
- **Photos are private.** Chore photos are stored securely and are never public. They're only shown inside the app to your family.
- **Kids don't need an email.** Kids sign in with a username, and password reset codes go to the parent.
- **Only parents approve.** Coins are only paid when a parent approves a chore. Kids can't change their own coins.
- **Profile changes are protected.** Changing a parent's email or phone needs the current password and sends an email notice.

---

## 9. Troubleshooting

| Problem | What to do |
| --- | --- |
| "invalid username or password" | Check the spelling. Kids: make sure **I'm a child** is selected and you're typing your username, not an email. If you still can't get in, use **Forgot password?** |
| No password reset email | Check your spam or junk folder. Wait a minute and tap **Try again**. Kids: the code goes to your parent's email, not yours. |
| "invalid code. check with your parent." | The household code was typed wrong. Copy it exactly from the parent's **Account** screen. |
| Username not accepted when signing up | Use 3 to 30 letters or numbers. Dots, dashes and underscores are OK; spaces and other symbols aren't. If the username is taken, pick another. |
| The camera won't open | Your phone may have blocked the camera for ChorePal. Open your phone's **Settings**, find **ChorePal**, and turn on **Camera**. |
| The photo check keeps saying the chore isn't done | Finish anything it mentioned. Take the photo in good light, from the same spot as the before photo. If you think it's wrong, ask your parent, who can see both photos. |
| A photo doesn't show up | Go back and open the chore again. Check your internet connection. |
| A chore isn't on my kid's list | Make sure the chore was assigned to the right kid, and that the kid has joined your household (they should be under **My kids** on your Account screen). |
| The app is stuck on the loading screen | Close ChorePal completely and open it again. If that doesn't help, log out and back in. |

---

## 10. Frequently Asked Questions

**Why does my kid take two photos?**
The before photo shows how things looked at the start. The photo check compares it with the after photo to see what changed. One photo on its own can't show that the work was actually done.

**Can the photo check get it wrong?**
Sometimes. That's why a parent always has the final say. Even after a photo passes, you approve the chore before any coins are paid, and you can always send it back.

**Can I have two parent accounts in one family?**
Not yet. Each family has one parent account, which creates the household. Kids join with the household code.

**Can I change how many coins a chore is worth?**
Yes, until your kid sends in their finished photo. Open the chore and tap **Edit chore**. You can change the coins and the due date.

**Can my kid use ChorePal on a shared family tablet or phone?**
Yes. Just log out and log back in as the right person.

**What happens to coins when a reward is bought?**
The coins come off right away and the reward appears under **To hand out** for the parent.

---

## 11. Contact Us

Questions or problems? Email **maiyegunabdul@gmail.com**.
