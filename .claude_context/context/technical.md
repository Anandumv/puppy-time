# Technical Guidelines (Updated)

- Use Supabase Auth for login (magic link or password)
- Use Supabase's real-time DB for syncing task/project data
- For GraphQL, define queries in `.graphql` files and auto-generate types
- In Flutter:
  - Use `graphql_flutter` or `ferry` for consuming GraphQL APIs
  - Maintain GraphQL hooks in feature folders
- Write Edge Functions in Supabase (JS/TS or Python via HTTP endpoint) for complex logic