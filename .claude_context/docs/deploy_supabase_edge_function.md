# Supabase Edge Function Deployment (Auto)

We use Supabase Edge Functions for backend logic where needed (e.g., assigning tasks, webhook handlers).

## 🧑‍💻 Dev Setup

1. Install the Supabase CLI

```bash
npm install -g supabase
```

2. Login to your Supabase project

```bash
supabase login
```

3. Initialize a project (if not already)

```bash
supabase init
```

4. Create a new function:

```bash
supabase functions new assign_task
```

This creates:
```
/supabase/functions/assign_task/index.ts
```

5. Write your logic in `index.ts` (use TypeScript).

6. Test locally:

```bash
supabase functions serve assign_task
```

## 🚀 Deploy to Supabase

```bash
supabase functions deploy assign_task
```

## ⏱️ Auto-deploy with GitHub Actions

Create `.github/workflows/deploy.yml`:

```yaml
name: Deploy Supabase Function

on:
  push:
    paths:
      - 'supabase/functions/**'

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: supabase/setup-cli@v1
        with:
          supabase-api-key: ${{ secrets.SUPABASE_KEY }}
      - run: supabase functions deploy assign_task
```

Set `SUPABASE_KEY` in your GitHub repo secrets.