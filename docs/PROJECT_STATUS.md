# Project Status

## Current Baseline

Phase 1 Foundation has already been initialized.

Current project setup:

- Flutter project scaffold exists.
- FVM config exists.
- `.codex/skills` and `AGENTS.md` are installed.
- Project uses `lib/src` architecture.
- Routing uses GetX through `GetMaterialApp`, `GetPage` and `AppPages`.
- State management standard is `flutter_bloc`/Cubit.
- DI setup exists in `lib/src/di`.
- Splash, Main and Home placeholder screens exist.
- Base widgets, utils, extensions and localization files exist.

Installed dependencies relevant to MVP:

- `get`
- `flutter_bloc`
- `equatable`
- `dio`
- `retrofit`
- `json_annotation`
- `shared_preferences`
- `cached_network_image`
- `intl`
- `url_launcher`

Still needed for upcoming phases:

- `xml` for RSS/Atom parsing.
- `assets/catalog` for country/provider JSON files.
- Optional local database later if saved/cache data becomes too large for simple storage.

## Next Focus

Current implementation status:

- Phase 2 Models and Provider Catalog: done
- Phase 3 Local User Preference: done
- Phase 4 Onboarding: done
- Phase 5 RSS Fetching: done
- Phase 6 Home Tabs: done
- Phase 7 Provider Detail: done
- Phase 8 Manage Sources and basic Settings: done

Still remaining for MVP polish:

- Improve article dedupe quality.
- Add better loading and empty skeleton states.
- Add source logos instead of initials fallback.
- Expand country catalog beyond Vietnam.
- Add more provider validation and monitoring.

What has been implemented:

1. Add catalog asset folder.
2. Add `countries.json` for Vietnam.
3. Add first provider catalog `providers_vn_vn.json`.
4. Create core models:
   - Country
   - Country-derived catalog language code
   - Provider
   - ProviderCategory
   - Article
   - UserPreference
   - SavedArticle
5. Create repository contracts/implementations under `lib/src/core/repository`.
6. Add onboarding flow.
7. Add Home tabs: Sites, Feed, Latest, Trending, Saved.
8. Add Provider Detail with dynamic category tabs.
9. Add Manage Sources screen.
10. Add basic Settings screen.
11. Add RSS parsing and in-app browser handoff for article links.
12. Add RSS article cache with 15-minute TTL and stale fallback.
13. Add pull-to-refresh force refresh.
14. Add Settings action to clear article cache.
15. Validate all Vietnam RSS category URLs.
16. Optimize Home to lazy-fetch RSS only when user opens Feed, Latest, or Trending.

## Project Architecture Decision

Use the current project standard:

```text
UI Page
-> BLoC/Cubit
-> Repository
-> API / Local Storage / RSS
```

Do not introduce Riverpod or a separate `domain/data/features` folder structure. New code should fit the existing `lib/src` layout.
