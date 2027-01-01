# Pirate Fury backend

Optional accounts and cloud saves, on Supabase. The game works without it; with no `[cloud]` lines in `game/project.godot` the account page is hidden.

- `supabase/migrations/202701010001_saves.sql`: table `public.saves` (one row a player, row level security: a player sees only their own row).
- `supabase/functions/delete-account`: deletes the caller's account; the save row goes with it.
- Client: `game/fury/cloud.gd` (sign-in with Google through Supabase in the browser, PKCE; return link `com.apps.winka.piratefury://login-callback`, added to the Android manifest by `game/addons/deeplink`).

## Setting up a project

1. Supabase project (Singapore). Run the migration in the SQL editor. Deploy the function with JWT verification off (it checks the pass itself): `supabase functions deploy delete-account --no-verify-jwt`.
2. Auth › URL configuration: add redirect URL `com.apps.winka.piratefury://login-callback`.
3. Auth › Providers › Google: client id and secret of a Google Cloud "Web application" OAuth client whose redirect URI is `https://<ref>.supabase.co/auth/v1/callback`.
4. `game/project.godot`: `[cloud]` `general/url="https://<ref>.supabase.co"` and `general/key="<publishable key>"`. Only the publishable key goes in the app; never the secret or service role key.
5. Test: `tools/cloud_test.gd` (see its header).
