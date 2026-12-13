---
description: Plan and build one vertical feature slice with tests (usage: /new-feature <feature name>)
---
1. Read AGENTS.md and the docs relevant to the feature. Summarize the requirements in <=10 lines.
2. Produce a plan artifact: files to add/change per layer, providers, routes, strings (en+hi), tests, risks. Wait for approval.
3. Create domain layer first (entities, repository interface, use case) with unit tests.
4. Implement data layer (datasource, DTOs, mappers, repository) with tests using fakes/mocks.
5. Implement presentation (provider, viewmodel, screen, widgets) using only theme tokens and ARB strings.
6. Add widget tests for loading, success, empty, error states.
7. Run `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze`, `dart format --set-exit-if-changed .`, `flutter test`.
8. Append interview notes to docs/interview-notes.md and an ADR if a design decision was made.
9. Report: files changed, test results (real output), what is not done, suggested Conventional Commit message.
