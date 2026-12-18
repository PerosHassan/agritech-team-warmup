# Team Warmup — AgriEdTech Innovators

A Streamlit to-do list app with Supabase email/password authentication and per-user tasks.

## Features
- Create an account and log in.
- Add tasks with optional descriptions.
- Mark tasks complete, reopen them, or delete them.
- Each user sees only their own tasks (Supabase Row Level Security).

## Setup
1. Create a project at https://supabase.com.
2. In Supabase SQL Editor, run `supabase_schema.sql`.
3. In Supabase Project Settings → API, copy the Project URL and anon/public (or publishable) key.
4. Install dependencies: `pip install -r requirements.txt`.
5. Create `.streamlit/secrets.toml` with:

```toml
SUPABASE_URL = "https://YOUR-PROJECT-ID.supabase.co"
SUPABASE_ANON_KEY = "YOUR_ANON_OR_PUBLISHABLE_KEY"
```

6. Run locally: `streamlit run app.py`.

## Deploy to Streamlit Community Cloud
1. Push this folder to a GitHub repository.
2. Deploy the repository at https://share.streamlit.io and choose `app.py`.
3. Add `SUPABASE_URL` and `SUPABASE_ANON_KEY` in the app's Secrets settings.
4. Open the public HTTPS URL and test account creation and task management.

## ATF evaluation checklist
- Create a separate disposable evaluator account.
- Sign in and create at least one task; mark it completed.
- Create at least one additional task and leave it open.
- Submit the public HTTPS app URL and GitHub repository URL.
- Share the disposable test account credentials privately with ATF, never in the public repository.

## Security
Never commit `.streamlit/secrets.toml` or a Supabase service-role key. Only use the anon/public or publishable key in this app. Do not publish test-account passwords in the README or source code.

## Known limitations
This is a warmup prototype. Password reset and advanced account-management flows are not included.
