# MVP Task Breakdown

## MVP Goal

Tạo bản app đầu tiên có thể dùng được để đọc tin từ RSS theo country/provider user chọn.

MVP không cần:

- Login
- Backend
- Push notification
- Full article reader
- Payment
- Ads

## Scope

### Countries

Ưu tiên:

```text
VN
AU
```

Nếu muốn nhanh hơn, bắt đầu chỉ với:

```text
VN
```

### Providers

Việt Nam nên bắt đầu với 5-7 provider có RSS ổn định.

Ví dụ candidate:

- VnExpress
- Tuổi Trẻ
- Thanh Niên
- Dân Trí
- VietnamNet
- Lao Động
- Người Lao Động

Provider chỉ được đưa vào catalog khi có RSS URL hoạt động.

### Screens

MVP screens:

1. Splash/boot decision
2. Select Country
3. Select Providers
4. Home TabView
5. Provider Detail
6. Manage Sources
7. Settings

### Home Tabs

MVP tabs:

- Sites
- Feed
- Latest
- Trending
- Saved

## Task List

### Setup

- [x] Create Flutter project.
- [x] Add base dependencies.
- [x] Create folder structure.
- [x] Add base theme/utils/widgets.
- [x] Add app router.
- [x] Add bottom tab shell.
- [x] Add `assets/catalog`.
- [x] Add RSS/browser dependencies: `xml`, `url_launcher`.

### Models

- [x] Create Country model.
- [x] Create Language model.
- [x] Create Provider model.
- [x] Create ProviderCategory model.
- [x] Create Article model.
- [x] Create UserPreference model.
- [x] Create SavedArticle model.

### Catalog

- [x] Create countries.json.
- [x] Create providers_vn_vn.json.
- [ ] Add provider logos or logo URLs.
- [x] Add RSS URLs for each category.
- [x] Implement catalog parser.
- [x] Implement ProviderRepository.

### Local Storage

- [x] Store selected country.
- [x] Store selected primary catalog language code.
- [x] Store followed provider IDs.
- [x] Store saved articles.
- [x] Store article cache.

### Onboarding

- [x] Select Country screen.
- [x] Auto-select catalog language from country.
- [x] Select Providers screen.
- [x] Select all recommended.
- [x] Skip for now.
- [x] Save onboarding state.

### RSS

- [x] HTTP fetch RSS URL.
- [x] Parse RSS XML.
- [ ] Parse Atom XML if needed.
- [x] Extract title.
- [x] Extract description.
- [x] Extract source URL.
- [x] Extract published time.
- [x] Extract image URL.
- [x] Add fallback image handling.
- [x] Add fallback missing time handling.
- [x] Add dedupe.
- [x] Add timeout/error handling.

### Articles UI

- [x] Article card with image/title/description/time.
- [x] No-image article card state.
- [x] Bookmark button.
- [ ] Share button if needed.
- [x] Open external browser.

### Home

- [x] Sites tab.
- [x] Feed tab.
- [x] Latest tab.
- [x] Trending tab fallback.
- [x] Saved tab.
- [x] Lazy RSS fetch for Feed/Latest/Trending.
- [x] Empty states.
- [x] Loading states.
- [x] Error states.

### Provider Detail

- [x] Provider header.
- [x] Dynamic category tabs.
- [x] Fetch article by selected category.
- [x] Pull to refresh.
- [x] Follow/unfollow.
- [x] Open article in browser.

### Manage Sources

- [x] List all providers for current country catalog.
- [x] Follow/unfollow toggle.
- [x] Search provider.
- [x] Select recommended.
- [ ] Empty state if no provider found.

### Settings

- [ ] Change country.
- [x] Open Manage Sources.
- [x] Clear cache.
- [ ] Show app version.

### QA

- [x] First launch onboarding works.
- [x] Returning user opens Home directly.
- [x] Followed providers persist after restart.
- [x] Saved articles persist after restart.
- [x] RSS failure does not crash app.
- [x] External browser opens article URL.
- [x] Empty state appears when no provider followed.
- [x] Provider detail category tabs match catalog.

## Definition Of Done

MVP hoàn thành khi:

- User chọn được country/provider.
- App fetch RSS thật.
- App hiển thị article card có image/title/description/time.
- Nhấn article mở browser ngoài.
- Sites chỉ show provider đã follow.
- Provider Detail có category tabs dynamic.
- Feed và Latest có dữ liệu từ provider đã follow.
- Saved bookmark hoạt động local.
- Manage Sources thêm/bớt provider được.
- App không crash khi RSS thiếu field hoặc một provider fetch lỗi.
