# Recipe Box — multi-user recipe app (Streamlit + Supabase)

A recipe site where everyone can browse a built-in library of recipes,
and logged-in users can add their own — private by default, or shared
publicly if they choose.

## What makes it "multi-user proof"

Data safety isn't left to the Python code. `schema.sql` turns on
**Row Level Security (RLS)** on the `recipes` table, with policies that
run inside Postgres itself:

- Anyone can `SELECT` rows that are public or built-in (`user_id is null`).
- A logged-in user can additionally `SELECT` their own rows, public or not.
- A user can only `INSERT`/`UPDATE`/`DELETE` rows where `user_id = auth.uid()`.

Even if there's a bug in the Streamlit app, or someone tampers with
requests from the browser, Postgres refuses any query that violates
these rules. The app also creates one Supabase client per browser
session (not a single shared global client), so one user's login
session can never bleed into another user's requests.

## 1. Create a Supabase project

1. Go to https://supabase.com, create a free project.
2. In **Authentication > Providers > Email**, email/password sign-up is
   on by default. For quick testing, you can turn off "Confirm email"
   so new accounts don't need to click a confirmation link.
3. In **Settings > API**, copy your **Project URL** and **anon public**
   key (not the `service_role` key — that one bypasses RLS).

## 2. Set up the database

In the Supabase dashboard, go to **SQL Editor > New query** and run,
in order:

1. `schema.sql` — creates the `recipes` table and RLS policies.
2. `seed_recipes.sql` — inserts ~20 built-in recipes everyone can see.

## 3. Configure secrets

Copy the example file:

```bash
cp .streamlit/secrets.toml.example .streamlit/secrets.toml
```

Edit `.streamlit/secrets.toml` and paste in your Project URL and anon key.

**Do not commit `.streamlit/secrets.toml` to git.**

## 4. Run locally

```bash
pip install -r requirements.txt
streamlit run app.py
```

## 5. Deploy on Streamlit Community Cloud

1. Push this project to a GitHub repo (excluding `secrets.toml`).
2. Go to https://share.streamlit.io, connect the repo, point it at `app.py`.
3. In the app's **Settings > Secrets**, paste the same two keys:

```toml
SUPABASE_URL = "https://YOUR-PROJECT-REF.supabase.co"
SUPABASE_KEY = "YOUR-ANON-PUBLIC-KEY"
```

4. Deploy. That's it — the same anon key is safe to expose publicly
   because RLS is what actually enforces permissions, not secrecy of the key.

## Project structure

```
recipe_app/
├── app.py                          # the Streamlit app
├── schema.sql                      # table + RLS policies (run first)
├── seed_recipes.sql                # ~20 built-in recipes (run second)
├── requirements.txt
├── .streamlit/
│   └── secrets.toml.example        # copy to secrets.toml and fill in
└── README.md
```

## Extending it

- Add a `favorites` table (`user_id`, `recipe_id`) with its own RLS
  policies if you want users to bookmark recipes.
- Add a `comments` or `ratings` table the same way.
- The `image_url` column is already there if you want to let users
  paste a photo link, or wire up Supabase Storage for uploads.
