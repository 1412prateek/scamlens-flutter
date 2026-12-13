# Rule: Flutter architecture
- Feature-first Clean Architecture. Layers: presentation -> domain <- data. Domain imports nothing from other layers.
- State: Riverpod with code generation (`@riverpod`). ViewModels are `Notifier`/`AsyncNotifier` classes.
- Navigation: go_router, typed routes, defined only in core/routing.
- Models: freezed + json_serializable for DTOs. Entities in domain are plain immutable classes (freezed ok).
- Mapping: DTO <-> entity mappers live in data/. Never leak DTOs to presentation.
- Errors: `Result<T>` (sealed Success/Err) with sealed `Failure`. Map exceptions at the data boundary only.
- Platform code: Kotlin only for the share-intake channel and anything Flutter plugins cannot do. Keep it small, typed, tested.
- The risk engine lives in packages/scam_risk_engine (pure Dart). The app depends on it via path dependency.
