# Implementation Plan

## Milestone 1: Project Setup

Status: completed by current scaffold.

Deliverables:

- Flutter project chạy được.
- App theme cơ bản.
- Routing cơ bản.
- State management setup.
- Base structure and project skills setup.

Current baseline:

- Flutter project exists.
- FVM exists.
- GetX routing exists in `lib/src/utils/app_pages.dart`.
- `flutter_bloc` exists and `HomeBloc` placeholder exists.
- `dio`, `retrofit`, `shared_preferences`, `cached_network_image`, `intl` are installed.
- `.codex/skills` and `AGENTS.md` define project standards.
- `lib/src` structure exists.

Still pending from foundation:

- Add `assets/catalog` once catalog work starts.
- Add bottom tab shell for Sites/Feed/Latest/Trending/Saved.
- Add `xml` and `url_launcher` dependencies before RSS/article opening work.

## Milestone 2: Models Và Catalog

Deliverables:

- Domain models.
- Provider catalog local.
- Repository đọc catalog.

Tasks:

- Define Country model in `lib/src/core/model`.
- Define Language model in `lib/src/core/model`.
- Define Provider model in `lib/src/core/model`.
- Define ProviderCategory model in `lib/src/core/model`.
- Define Article model in `lib/src/core/model`.
- Add local JSON catalog.
- Implement LocalProviderCatalogDataSource.
- Implement ProviderRepository in `lib/src/core/repository`.

Done khi:

- App đọc được countries.
- App đọc được providers theo country catalog.
- Có thể render list provider từ local catalog.

## Milestone 3: User Preferences

Deliverables:

- Lưu country/catalog language code/followed providers local.

Tasks:

- Implement UserPreference model.
- Implement local preference storage.
- Implement UserPreferenceRepository in `lib/src/core/repository`.
- Add methods set/get selected country.
- Add methods set/get selected catalog language code.
- Add methods follow/unfollow provider.

Done khi:

- Restart app vẫn giữ selected country/catalog language code/provider.

## Milestone 4: Onboarding

Deliverables:

- Select Country screen.
- Select Providers screen.

Tasks:

- Build Select Country UI.
- Build Select Providers UI.
- Add Select all recommended.
- Add Choose manually.
- Add Skip for now.
- Save user preference.
- Navigate to Home.

Done khi:

- User mới vào app chọn xong onboarding và vào Home.
- User đã onboarding thì mở app vào Home thẳng.

## Milestone 5: RSS Fetching

Deliverables:

- Fetch RSS từ provider/category.
- Parse thành Article.

Tasks:

- Implement RSS HTTP client.
- Implement RSS parser.
- Implement RSS image extractor.
- Implement Article mapper.
- Implement fallback rules.
- Implement basic dedupe.
- Implement NewsRepository in `lib/src/core/repository`.

Done khi:

- Fetch được bài thật từ ít nhất một RSS URL.
- Article có title, description, publishedAt, sourceUrl.
- Image có nếu RSS cung cấp.

## Milestone 6: Home Tabs

Deliverables:

- Home TabView hoàn chỉnh bản đầu.

Tabs:

- Sites
- Feed
- Latest
- Trending
- Saved

Tasks:

- Build bottom tab navigation.
- Build Sites tab from followed providers.
- Build Feed tab from followed providers.
- Build Latest tab sorted by time.
- Build Trending tab fallback.
- Build Saved tab placeholder hoặc local saved data.

Done khi:

- Home render đúng theo provider user follow.
- Empty states hoạt động khi chưa follow provider.

## Milestone 7: Provider Detail

Deliverables:

- Provider detail với dynamic category tabs.

Tasks:

- Build Provider Detail header.
- Build dynamic category tab bar.
- Fetch articles for selected category.
- Add loading/error/empty states.
- Add follow/unfollow action.
- Open external browser when tapping article.

Done khi:

- Vào provider detail từ Sites.
- Category tabs khác nhau theo từng provider.
- Nhấn article mở browser ngoài.

## Milestone 8: Saved Articles

Deliverables:

- Bookmark article.
- Saved tab hiển thị saved articles.

Tasks:

- Implement SavedArticle model.
- Implement local saved article data source.
- Implement SavedArticleRepository.
- Add bookmark action on article card.
- Add remove bookmark.
- Render Saved tab.

Done khi:

- Bookmark persist sau khi restart app.
- Saved article vẫn còn dù user unfollow provider.

## Milestone 9: Manage Sources Và Settings

Deliverables:

- Manage Sources screen.
- Settings screen.

Tasks:

- Build Manage Sources list.
- Add follow/unfollow toggles.
- Add search provider.
- Add Select recommended.
- Build Settings screen.
- Add change country.
- Add clear cache.

Done khi:

- User có thể thêm/bớt provider sau onboarding.
- Đổi country reload đúng provider catalog.

## Milestone 10: Polish

Deliverables:

- App đủ ổn để demo/test thực tế.

Tasks:

- Pull to refresh.
- Better article card UI.
- Placeholder images.
- Time ago formatting.
- Cache stale data.
- Network error handling.
- Per-provider fetch failure handling.
- Basic dark mode.

Done khi:

- App vẫn usable khi một vài RSS lỗi.
- App có loading/empty/error states rõ ràng.
- Không crash khi RSS thiếu field.

## Suggested Build Order

Thứ tự triển khai thực tế:

1. Setup project.
2. Add catalog + render provider list.
3. Add user preference.
4. Build onboarding.
5. Implement RSS fetch/parser.
6. Build article card.
7. Build Sites + Provider Detail.
8. Build Feed + Latest.
9. Build Saved.
10. Build Manage Sources + Settings.
11. Polish.

## Risks

- RSS format mỗi provider khác nhau.
- Một số provider không có image trong RSS.
- Một số RSS URL có thể đổi.
- Fetch nhiều provider có thể chậm.
- Trending không chuẩn nếu chưa có backend.

## Mitigation

- Provider catalog chỉ đưa provider có RSS ổn định.
- Parser có fallback rõ.
- Article card phải support no-image state.
- Fetch song song có limit.
- Cache local.
- Trending MVP fallback từ `trend` nếu có, ngược lại từ `latest`.
