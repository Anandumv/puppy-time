# GraphQL Codegen Setup for Flutter (Ferry or graphql_flutter)

## Option 1: Using Ferry

Install dependencies:
```bash
flutter pub add ferry ferry_flutter gql_http_link gql_codegen build_runner
```

Define `.graphql` queries inside `lib/graphql/queries/`

Example: `lib/graphql/queries/get_tasks.graphql`
```graphql
query GetTasks(\$projectId: uuid!) {
  tasks(where: { project_id: { _eq: \$projectId } }, order_by: { created_at: desc }) {
    id
    title
    status
    created_at
  }
}
```

Add `build.yaml`:
```yaml
targets:
  $default:
    builders:
      gql_build|ast_builder:
        options:
          schema: lib/graphql/schema.graphql
          queries_glob: lib/graphql/queries/*.graphql
```

Run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Option 2: graphql_flutter with Introspection

1. Use [graphql-code-generator](https://the-guild.dev/graphql/codegen):
```bash
npm install -g @graphql-codegen/cli
```

2. Create `codegen.yaml`:
```yaml
schema: https://your-supabase-project.supabase.co/graphql/v1
documents: lib/graphql/queries/*.graphql
generates:
  lib/graphql/generated/graphql_api.dart:
    plugins:
      - dart
```

3. Run:
```bash
graphql-codegen
```