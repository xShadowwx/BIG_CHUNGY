# BIG CHUNGY

A simple private two-person chat starter with Supabase authentication, live messages, and file uploads.

## 1. Create the backend
1. Create a Supabase project at https://supabase.com/dashboard.
2. In **SQL Editor**, run the complete contents of `schema.sql`.
3. In **Project Settings → API** (or the Connect dialog), copy the Project URL and the publishable/anon key.
4. In `index.html`, replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY` with those two values. These are browser public credentials; never put a service-role key in this page.

## 2. Deploy
This is a static website. Enable GitHub Pages for this repository: **Settings → Pages → Deploy from a branch → main → /(root) → Save**. After the workflow finishes, the site will be at https://xshadowwx.github.io/BIG_CHUNGY/.

## 3. Allow only your two accounts
1. Create both accounts using the website's **Create account** button.
2. In Supabase SQL Editor, run this command after replacing both example addresses with the exact account emails:
   `insert into public.chat_members (email) values ('you@example.com'), ('friend@example.com');`
3. Only those two listed email addresses can read messages or access uploaded files. You can then disable public sign-ups in Supabase Authentication settings.
4. Keep the GitHub repository private if you want the source code private.

## Notes
- Messages and files are stored in Supabase, so they remain available across devices and after closing the browser.
- The file bucket is private, and the website creates temporary signed download links. Only the two emails listed in `chat_members` can read or upload files.
- Keep uploads under 20 MB. Do not upload sensitive documents.
