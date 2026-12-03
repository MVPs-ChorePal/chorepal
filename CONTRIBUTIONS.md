**Team Contributions**

**Rue Desta**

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

**Mark Oluoni**
