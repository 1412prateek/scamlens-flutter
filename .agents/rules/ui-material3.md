# Rule: UI / Material 3
- Theme in core/theme: ColorScheme.fromSeed(seed brand color), light + dark, TextTheme via Material 3 type scale.
- Use Material 3 components (FilledButton, NavigationBar, SearchBar, Card.filled/outlined, SegmentedButton, Chip, BottomSheet).
- Verdict tokens (ThemeExtension<VerdictColors>): confirmedThreat, highRisk, suspicious, lowSignals, unknown.
  Each has container/onContainer colors, an icon and a localized label. Never rely on color alone.
- Layout: responsive with LayoutBuilder/Breakpoints; max content width on tablets; SafeArea; edge-to-edge on Android.
- Copy tone: calm, specific, non-alarming, no jargon. Short sentences. Give ONE clear next action first.
- Every screen defines loading, empty, error and offline states.
- Respect reduced motion; use subtle M3 motion only.
