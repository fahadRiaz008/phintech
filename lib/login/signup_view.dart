// Public signup was removed on 2026-12-13 at Fahad's request:
// anyone could create an Admin account from the signup screen.
// Accounts are now created only by the Admin from the Admin panel
// (create-user Edge Function), and the database lockdown in
// supabase/phase1d_signup_lockdown.sql makes sure a public signup
// can never become an admin, even through the API directly.
