# BIG CHUNGY

A simple private two-person chat starter with Supabase authentication, live messages, and file uploads.

## 1. Create the backend
1. Create a Supabase project at https://supabase.com/dashboard.
2. In **SQL Editor**, run the complete contents of `schema.sql`.
3. In **Project Settings → API** (or the Connect dialog), copy the Project URL and the publishable/anon key.
4. In `index.html`, replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_ANON_KEY` with those two values. These are browser public credentials; never put a service-role key in this page.

## 2. Deploy
This is a static website. Enable GitHub Pages for this repository: **Settings → Pages → Deploy from a branch → main → /(root) → Save**. After the workflow finishes, the site will be at https://xshadowwx.github.io/BIG_CHUNGY/.

## 3. Accounts and privacy
Create accounts for only the two people who should use the chat. The SQL policies restrict access to signed-in accounts, but they do not restrict sign-ups to a specific email pair. For a genuinely closed two-person room, turn off public sign-ups after both accounts exist, and invite/create the second account through Supabase's user-management controls. Do not share the GitHub repository publicly if you want its source private.

## Notes
- Messages and files are stored in Supabase, so they remain available across devices and after closing the browser.
- The file bucket is private. This starter lists files and uses a public URL only in the UI; for a private bucket, downloads should use signed URLs. Replace the file-list link generation with `createSignedUrl(name, 3600)` before relying on file privacy. The upload policy permits signed-in users to upload.
- Keep uploads under 20 MB. Do not upload sensitive documents.
