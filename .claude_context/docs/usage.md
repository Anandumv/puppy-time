# Claude Context Usage (Updated)

## Supabase Integration
- Use Supabase for auth, DB, and storage.
- Use `generate_supabase_function.md` to scaffold backend logic as Edge Functions.
- Define DB tables and policies in Supabase console.

## GraphQL Integration
- Create `.graphql` query files and run codegen to get typed queries.
- Use `graphql_flutter` or `ferry` in Flutter to handle queries/mutations.
- Use `generate_graphql_query.md` to scaffold new operations.

Load `.claude_context/` in Claude and prompt like:
> "Generate a GraphQL mutation to create a task and use it in a Flutter Riverpod provider."