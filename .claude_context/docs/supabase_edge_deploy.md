# Supabase Edge Function Auto-Deployment (GitHub Actions)

## 1. Install Supabase CLI

```bash
npm install -g supabase
```

## 2. Structure

```
/supabase/
  └── functions/
      └── assign_task/
          └── index.ts
```

## 3. Deploy Manually

```bash
supabase functions deploy assign_task
```

## 4. GitHub Actions Workflow

`.github/workflows/deploy-edge.yml`:

```yaml
name: Deploy Supabase Edge Functions

on:
  push:
    paths:
      - "supabase/functions/**"
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Install Supabase CLI
        run: npm install -g supabase
      - name: Deploy Functions
        run: supabase functions deploy assign_task
        env:
          SUPABASE_ACCESS_TOKEN: \${{ secrets.SUPABASE_ACCESS_TOKEN }}
```

## 5. Setup Secret

Add `SUPABASE_ACCESS_TOKEN` in your repo’s GitHub Secrets.