# GraphQL Codegen Setup (Flutter)

We use `.graphql` files and generate typed Dart classes using [ferry_generator] or [graphql_codegen].

## Recommended Tool: `graphql_codegen`

### 🔧 Setup

1. Add dependencies to `pubspec.yaml`:

```yaml
dependencies:
  graphql: ^5.0.0
  graphql_flutter: ^6.0.1

dev_dependencies:
  build_runner: ^2.3.3
  graphql_codegen: ^0.10.0
```

2. Create `.graphql` query/mutation files inside `/lib/graphql/queries/`.

3. Create `build.yaml` config:

```yaml
targets:
  $default:
    builders:
      graphql_codegen:
        options:
          clients:
            - graphql
```

4. Run codegen:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

5. Use the generated classes in your Riverpod or Bloc architecture.

---

## Directory Structure

```
lib/
└── graphql/
    ├── queries/
    │   └── get_tasks.graphql
    └── generated/
        └── get_tasks.req.g.dart
```