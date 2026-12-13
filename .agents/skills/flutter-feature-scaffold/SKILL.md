---
name: flutter-feature-scaffold
description: Use when adding a new feature module to the ScamLens Flutter app. Gives the exact folder layout and provider/viewmodel patterns.
---
# Feature scaffold
```
lib/features/<feature>/
  domain/{entities,repositories,usecases}/
  data/{datasources,models,repositories}/
  presentation/{providers,viewmodels,screens,widgets}/
test/features/<feature>/{domain,data,presentation}/
```
Create ONLY the folders you need now.

## Patterns
- Repository interface in domain; implementation + provider override in data.
- Use case = one public `call()` method returning `Future<Result<T>>`.
- ViewModel = `@riverpod class XViewModel extends _$XViewModel` exposing an immutable state (freezed union or AsyncValue).
- Screen = `ConsumerWidget`; reads viewmodel; contains no business logic; strings from `AppLocalizations`.
- Route registered in core/routing/app_router.dart.
