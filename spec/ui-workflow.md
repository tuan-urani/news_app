# UI Workflow

## Onboarding
**Path**: `lib/src/ui/onboarding`

### 1. Description
Goal: collect the user's country and followed news providers before entering Home.

Features:
- Country selection controls the provider catalog.
- The country primary catalog language code is selected automatically.
- Provider selection lets users follow recommended or custom sources.
- The screen uses semantic theme tokens for background, selection cards, provider tiles, step header typography, and bottom actions.
- Loading uses themed skeleton rows instead of a full-screen spinner.
- Bottom actions are responsive: Continue is full-width on country step; provider step separates Back/Done from Skip to avoid compact-width overflow.

### 2. UI Structure
- Screen: `OnboardingPage`
- Components:
  - `OnboardingStepHeader`: localized step title and subtitle.
  - Country selection tiles: country native name, English name, and accent selected state.
  - `ProviderTile`: shared provider row with custom accent checkbox state.
  - `_OnboardingLoadingView`: header and tile skeleton state.
  - Bottom actions: Back, Skip for now, Continue, and Done.

### 3. User Flow & Logic
1. `OnboardingPage` obtains `OnboardingBloc` from GetX and calls `load()`.
2. `load()` reads supported countries, selects the first country, derives its primary catalog language code, and loads providers for that catalog.
3. Selecting another country reloads providers using that country's primary catalog language code.
4. Continue moves directly from country selection to provider selection.
5. Done saves selected country, derived catalog language code, followed providers, and onboarding completion.
6. Skip for now saves recommended providers when the user has not selected sources.

### 4. Key Dependencies
- `OnboardingBloc`
- `ProviderRepository`
- `UserPreferenceRepository`
- `AppPages.main`

### 5. Notes & Known Issues
- `selectedLanguageCode` remains in preferences as an internal catalog code for existing Home, Manage Sources, and Provider Detail repository calls.
- There is no separate user-facing language selection step.

## Home
**Path**: `lib/src/ui/home`

### 1. Description
Goal: provide the main news reading surface with target-style top navigation and a drawer for secondary actions.

Features:
- Top tabs: Site, Today, and Trend.
- Drawer actions: Favorite Articles, Add sources, and Settings, presented as themed action cards.
- Site view lists followed providers.
- Today view shows the existing feed article list.
- Trend view shows the repository trending list from provider categories with `id = trend`; providers without a trend RSS are excluded from this tab.
- Today and Trend fetch RSS once per load/refresh, then reveal articles locally in batches of 20 as the user scrolls.
- Favorite Articles is opened from the drawer and shows saved articles without adding it to the top tab list.
- Tapping an article opens its source URL with the platform in-app browser view through `url_launcher`.
- The main surface uses the app semantic theme: navy top navigation, accent selected states, neutral background, white article/source cards, and tokenized text colors.

### 2. UI Structure
- Screen: `HomePage`
- Components:
  - `HomeNavigationHeader`: app header, menu trigger, notification visual, settings action, and top tab list.
  - `HomeDrawer`: themed app drawer with primary header and surface action tiles for implemented actions.
  - `HomeBody`: skeleton loading, error, site, today, trend, and saved article content.
  - `ArticleCard`: shared article row with themed surface, border, typography, bookmark state, image, and metadata.
  - `ProviderTile` / provider source rows: shared source presentation with themed selected state, provider avatar, title, description, and trailing action.

### 3. User Flow & Logic
1. `HomePage` obtains `HomeBloc` from GetX and calls `load()`.
2. `load()` reads preferences, followed providers, and saved articles.
3. The Site tab displays followed providers and opens provider detail on provider tap.
4. The Today tab calls `selectTab(HomeTab.today)` and loads the existing feed articles.
5. The Trend tab calls `selectTab(HomeTab.trend)`, loads `NewsRepository.getTrending()`, and only merges providers that define a trend/hot RSS category.
6. Article tabs initially render 20 items; scrolling near the end calls `loadMoreCurrentTab()` to increase the visible count by 20 without another network request.
7. The drawer Favorite Articles action calls `showSavedArticles()` and renders saved articles outside the top-tab state.
8. Add sources and Settings open existing routes, then refresh Home data when returning.
9. Tapping an article delegates to `ArticleLauncher`, validates an HTTP/HTTPS source URL, and opens it with `url_launcher` in-app browser mode. Failures show the localized snack bar using the global snack bar theme.
9. Tapping an article validates the article URL and launches it with `LaunchMode.inAppBrowserView`; invalid or failed launches show the localized article-open error.

### 4. Key Dependencies
- `HomeBloc`
- `ProviderRepository`
- `UserPreferenceRepository`
- `NewsRepository`
- `SavedArticleRepository`
- `AppPages.manageSources`, `AppPages.settings`, `AppPages.providerDetail`
- `ArticleLauncher`

### 5. Notes & Known Issues
- The notification icon is visual only in this iteration.
- Rate, Share, Contact, and About are intentionally excluded because there are no implemented flows for them yet.
- Home visual styling has been aligned to `AppColors` and `AppStyles`; remaining app screens may still use legacy `colorXXXX` tokens until their rollout phase.

## Manage Sources
**Path**: `lib/src/ui/manage_sources`

### 1. Description
Goal: let users search available news providers and choose which sources should appear in their Home feed.

Features:
- The screen uses the app semantic theme for its app bar, background, search field, provider cards, and selected states.
- Search filters providers by name or description.
- Selected sources use an accent surface, accent border, and custom check indicator.
- Loading uses themed skeleton rows instead of a full-screen spinner.
- Empty and error states reuse `EmptyStateView`.

### 2. UI Structure
- Screen: `ManageSourcesPage`
- Components:
  - `_ManageSourcesSearchField`: local themed source search input.
  - `ProviderTile`: shared provider card with selected state and source metadata.
  - `_SourceCheckbox`: local themed selected/unselected indicator.
  - `_ManageSourcesLoadingView`: search and source-list skeleton state.

### 3. User Flow & Logic
1. `ManageSourcesPage` obtains `ManageSourcesBloc` from GetX and calls `load()`.
2. `load()` reads the current preference, then loads providers for the saved catalog country/language.
3. Typing in search calls `search()` and updates `filteredProviders`.
4. Tapping a provider row or selected indicator calls `toggleProvider()`, persists the followed provider ids, and updates selected UI.
5. The app bar recommended action calls `selectRecommended()` and replaces the followed ids with recommended providers.

### 4. Key Dependencies
- `ManageSourcesBloc`
- `ProviderRepository`
- `UserPreferenceRepository`
- `ProviderTile`

## Settings
**Path**: `lib/src/ui/settings`

### 1. Description
Goal: provide app maintenance and navigation actions from a small themed settings surface.

Features:
- The screen uses the app semantic theme for background, app bar, icon containers, cards, borders, and typography.
- Users can open Manage Sources.
- Users can clear cached articles and receive a snack bar confirmation.
- Users can reset onboarding and return to the splash flow.

### 2. UI Structure
- Screen: `SettingsPage`
- Components:
  - `_SettingsActionTile`: local reusable action row with icon container, title, chevron, and ink response.

### 3. User Flow & Logic
1. `SettingsPage` obtains `SettingsController` from GetX.
2. Manage Sources opens `AppPages.manageSources`.
3. Clear article cache calls `NewsRepository.clearCache()` and shows the localized confirmation snack bar.
4. Reset onboarding calls `UserPreferenceRepository.reset()` and navigates to `AppPages.splash`.

### 4. Key Dependencies
- `SettingsController`
- `NewsRepository`
- `UserPreferenceRepository`
- `AppPages.manageSources`, `AppPages.splash`

## Provider Detail
**Path**: `lib/src/ui/provider_detail`

### 1. Description
Goal: show articles for one provider with category filtering, follow/unfollow, bookmarks, refresh, and local load more.

Features:
- Provider header with logo, name, description, and follow action.
- Themed provider header card with tokenized surface, border, typography, and full-width follow/unfollow action.
- Horizontal category chips from the provider RSS catalog with accent selected state.
- Article list for the selected category.
- Loading uses themed header, chip, and article skeletons.
- Empty/error states reuse `EmptyStateView`.
- Pull-to-refresh fetches the selected RSS category again.
- Provider detail fetches up to 100 RSS items per category, initially renders 20, then reveals 20 more as the user scrolls.
- Tapping an article opens its source URL with the platform in-app browser view through `url_launcher`.

### 2. UI Structure
- Screen: `ProviderDetailPage`
- Components:
  - `ProviderDetailHeader`: provider identity, website, description, and follow/unfollow action.
  - `ProviderCategoryChips`: horizontal category selector.
  - `ProviderDetailLoadingView` / `ProviderArticleLoadingList`: skeleton loading states.
  - `_ProviderArticles`: refresh, empty state, and visible article batching.
  - `_ProviderArticleListView`: scroll listener and article list rendering with `ArticleCard`.

### 3. User Flow & Logic
1. `ProviderDetailPage` receives `providerId` from route arguments.
2. `ProviderDetailBloc.load()` resolves the provider and selects its latest category by default.
3. `selectCategory()` fetches the category RSS with a 100 item limit and resets the visible article count to 20.
4. Pull-to-refresh re-fetches the selected category.
5. Scrolling near the end calls `loadMoreArticles()` to reveal the next local batch without another RSS request.
6. Tapping an article validates the article URL and launches it with `LaunchMode.inAppBrowserView`; invalid or failed launches show the localized article-open error.

### 4. Key Dependencies
- `ProviderDetailBloc`
- `ProviderRepository`
- `UserPreferenceRepository`
- `NewsRepository`
- `SavedArticleRepository`
- `ArticleLauncher`
