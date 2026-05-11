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
- Today view shows feed articles in a vertical swipe reader.
- Trend view shows repository trending articles in the same vertical swipe reader; providers with a `trend` RSS use it, otherwise they fall back to `latest`.
- Today and Trend fetch RSS once per load/refresh, initially expose 20 articles, then reveal local batches of 20 when the reader reaches near the end.
- Favorite Articles is opened from the drawer and shows saved articles with a dedicated header state: back button plus title only, without notification/settings actions or the Site/Today/Trend tab strip.
- Tapping an article opens its source URL with the platform in-app browser view through `url_launcher`.
- Reader actions below each article card support Save, Read full, and native Share.
- The main surface uses the app semantic theme: navy top navigation, accent selected states, neutral background, white article/source cards, and tokenized text colors.

### 2. UI Structure
- Screen: `HomePage`
- Components:
  - `HomeNavigationHeader`: app header, menu trigger, notification visual, settings action, top tab list, and saved-articles back-title mode.
  - `HomeDrawer`: themed app drawer with primary header and surface action tiles for implemented actions.
  - `HomeBody`: skeleton loading, error, site, today, trend, and saved article content.
  - `HomeArticleSwipeReader`: drag card-stack reader for Today and Trend with card summary, placeholder visual fallback, local load-more trigger, vertical/horizontal swipe gestures, and fixed article actions.
  - `ArticleCard`: shared article row with themed surface, border, typography, bookmark state, image, and metadata.
  - `ProviderTile` / provider source rows: shared source presentation with themed selected state, provider avatar, title, description, and trailing action.

### 3. User Flow & Logic
1. `HomePage` obtains `HomeBloc` from GetX and calls `load()`.
2. `load()` reads preferences, followed providers, and saved articles.
3. The Site tab displays followed providers and opens provider detail on provider tap.
4. The Today tab calls `selectTab(HomeTab.today)` and loads the existing feed articles.
5. The Trend tab calls `selectTab(HomeTab.trend)`, loads `NewsRepository.getTrending()`, and merges each provider's `trend` category when available or `latest` as the MVP fallback.
6. Article tabs initially render 20 reader cards; dragging up or right-to-left advances to the next article, while dragging down or left-to-right moves to the previous article. Swiping near the end calls `loadMoreCurrentTab()` to increase the visible count by 20 without another network request.
7. The drawer Favorite Articles action calls `showSavedArticles()`, changes the header to a back button and Favorite Articles title, hides notification/settings actions and the Site/Today/Trend tabs, and renders saved articles outside the top-tab state.
8. Tapping the Favorite Articles back button calls `hideSavedArticles()` and returns to the previous Home tab state.
9. Add sources and Settings open existing routes, then refresh Home data when returning.
10. Read full delegates to `ArticleLauncher`, validates an HTTP/HTTPS source URL, and opens it with `url_launcher` in-app browser mode. Failures show the localized snack bar using the global snack bar theme.
11. Save toggles the existing saved-article repository state and updates the active reader card.
12. Share delegates to `ArticleSharer`, which opens the platform share sheet with the article title and URL.

### 4. Key Dependencies
- `HomeBloc`
- `ProviderRepository`
- `UserPreferenceRepository`
- `NewsRepository`
- `SavedArticleRepository`
- `AppPages.manageSources`, `AppPages.settings`, `AppPages.providerDetail`
- `ArticleLauncher`
- `ArticleSharer`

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
2. `load()` reads the current preference, then loads providers for the saved country-derived catalog code.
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
- Users can switch the app language from a dropdown without affecting the provider catalog language saved during onboarding.
- Users can reset onboarding and return to the splash flow.

### 2. UI Structure
- Screen: `SettingsPage`
- Components:
  - `_SettingsActionTile`: local reusable action row with icon container, title, chevron, and ink response.
  - `_SettingsLanguageTile`: local settings row with the shared icon treatment and a trailing language dropdown.

### 3. User Flow & Logic
1. `SettingsPage` obtains `SettingsController` from GetX.
2. Manage Sources opens `AppPages.manageSources`.
3. Language reads the persisted app locale, updates the dropdown selection, saves changes through `UserPreferenceRepository.setAppLocaleCode()`, and calls `Get.updateLocale()` immediately.
4. Reset onboarding calls `UserPreferenceRepository.reset()` and navigates to `AppPages.splash`.

### 4. Key Dependencies
- `SettingsController`
- `UserPreferenceRepository`
- `AppPages.manageSources`, `AppPages.splash`

## Provider Detail
**Path**: `lib/src/ui/provider_detail`

### 1. Description
Goal: show articles for one provider with category filtering, follow/unfollow, bookmarks, refresh, and local load more.

Features:
- Provider header with logo, name, description, and a fit-content follow action anchored at the top-right of the header card.
- Themed provider header card with tokenized surface, border, typography, and compact follow/unfollow action.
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
