# Technical Plan

## Mục Tiêu

Xây dựng một ứng dụng đọc tin đa quốc gia, không cần login. User chọn country và provider muốn follow; app tự chọn primary catalog language code của country. App fetch RSS trực tiếp ở phía mobile trong MVP, normalize dữ liệu thành article metadata và mở bài viết bằng browser ngoài.

Kiến trúc phải chuẩn bị sẵn để sau này migrate sang backend aggregator mà không phải viết lại UI.

## Assumptions

- Mobile app dùng Flutter.
- Project đã được init sẵn với structure chuẩn dưới `lib/src`.
- Routing dùng GetX (`GetMaterialApp`, `GetPage`, `AppPages`).
- State management dùng `flutter_bloc`/Cubit.
- Dependency wiring dùng GetX Binding và DI graph trong `lib/src/di`.
- Không có login/account trong MVP.
- Dữ liệu user lưu local trên thiết bị.
- Provider catalog do mình control.
- Tin tức lấy từ RSS URL trong provider catalog.
- Article không lưu full content.
- Nhấn article sẽ mở external browser.

## Phases

### Phase 1: App Foundation

Mục tiêu: tạo base project và cấu trúc kỹ thuật.

Status: completed by current project scaffold.

Hiện đã có:

- Flutter project với Android/iOS/Web/Desktop scaffold.
- FVM config.
- `.codex/skills` và `AGENTS.md` cho project rules.
- `lib/src` structure.
- GetX routing qua `AppPages`.
- Splash, Main, Home placeholder.
- `flutter_bloc`, `dio`, `retrofit`, `shared_preferences`, `cached_network_image`, `intl`.
- Common widgets/base UI utilities.

Packages còn cần thêm khi bắt đầu Phase 4:

```text
xml
url_launcher
```

Local database như `drift`, `isar` hoặc `hive` có thể thêm ở Phase 8 nếu cache/saved articles vượt quá nhu cầu của `shared_preferences`.

### Phase 2: Domain Models

Mục tiêu: định nghĩa model độc lập với RSS.

Models:

- Country
- Language
- Provider
- ProviderCategory
- Article
- UserPreference
- SavedArticle

Nguyên tắc:

- UI chỉ dùng model đã normalize.
- RSS parser chỉ nằm trong data layer.
- Backend API sau này cũng trả về shape tương đương domain model.
- Model đặt theo project standard trong `lib/src/core/model`.
- Repository đặt trong `lib/src/core/repository`.
- BLoC/Cubit của từng feature đặt trong `lib/src/ui/<feature>/bloc` hoặc `interactor`.

### Phase 3: Provider Catalog

Mục tiêu: country nào show provider nào là do mình quyết định.

MVP dùng local JSON bundled trong app:

```text
assets/catalog/countries.json
assets/catalog/providers_vn_vn.json
assets/catalog/providers_au_au.json
```

Catalog có thể chuyển sang remote JSON sau này để update provider/RSS URL mà không cần release app mới.

### Phase 4: RSS Fetching

Mục tiêu: fetch RSS thật và normalize thành Article.

Tasks:

- Fetch RSS URL theo provider/category.
- Parse RSS/Atom XML.
- Extract title, description, publishedAt, sourceUrl, imageUrl.
- Extract image từ media/enclosure/description HTML nếu có.
- Fallback khi thiếu image, description hoặc publishedAt.
- Dedupe article theo sourceUrl hoặc normalized title.
- Cache kết quả local.

### Phase 5: Onboarding

Screens:

1. Select Country
2. Select Providers

Actions:

- Select all recommended
- Choose manually
- Skip for now

Sau onboarding lưu:

```text
selectedCountryCode
selectedLanguageCode
followedProviderIds
```

`selectedLanguageCode` là internal catalog code được derive từ country, không phải lựa chọn riêng của user.

### Phase 6: Home TabView

Tabs:

- Sites
- Feed
- Latest
- Trending
- Saved

Rules:

- Sites chỉ hiển thị provider user đã follow.
- Feed tổng hợp bài từ provider đã follow.
- Latest sort theo publishedAt desc.
- Trending MVP fallback từ category `trend` nếu có, ngược lại dùng `latest`.
- Saved độc lập với follow state.

### Phase 7: Provider Detail

Màn Provider Detail gồm:

- Provider header.
- Logo, name, country, catalog language code.
- Follow/unfollow.
- Dynamic category tabs.
- Article list theo category.

Category tabs lấy từ provider catalog. Provider nào có category nào thì show category đó.

### Phase 8: Manage Sources Và Settings

Manage Sources:

- Show tất cả provider của country catalog hiện tại.
- Follow/unfollow.
- Search provider.
- Select recommended.
- Unselect all.

Settings:

- Change country.
- Manage sources.
- Dark mode.
- Clear cache.
- App version.

### Phase 9: Polish Và Reliability

Tasks:

- Loading state.
- Empty state.
- Error/retry state.
- Pull to refresh.
- Offline cache fallback.
- Placeholder image.
- Time ago formatting.
- Basic dark mode.

### Phase 10: Migration Readiness

Ngay từ MVP, code phải đi qua interface:

```text
NewsRepository -> NewsDataSource
```

MVP:

```text
NewsDataSource = RssNewsDataSource
```

Sau này:

```text
NewsDataSource = ApiNewsDataSource
```

UI không biết dữ liệu đến từ RSS hay backend.

## MVP Definition

MVP đầu tiên nên giới hạn:

- 1-2 country.
- Việt Nam là country ưu tiên.
- 5-7 provider đầu tiên.
- Mỗi provider có Latest và một vài category chính nếu RSS ổn định.
- Không có login.
- Không có push notification.
- Không có full article reader.

## Acceptance Criteria

- User có thể chọn country/provider trong onboarding.
- App lưu lựa chọn local.
- Home hiển thị đúng các tab.
- Sites chỉ hiển thị provider đã follow.
- Provider Detail hiển thị category tabs dynamic.
- Feed/Latest lấy được tin thật từ RSS.
- Article card có image/title/description/time.
- Nhấn article mở external browser.
- User có thể bookmark và xem trong Saved.
- User có thể thêm/bớt provider trong Manage Sources.
