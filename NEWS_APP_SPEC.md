# News App Spec

## Mục Tiêu

Ứng dụng là một news aggregator đa quốc gia. Người dùng chọn quốc gia, ngôn ngữ và các nguồn tin muốn theo dõi. Sau đó app hiển thị tin tức từ các provider đã follow theo nhiều tab như Sites, Feed, Latest, Trending và Saved.

App không copy nội dung bài báo đầy đủ. Khi người dùng nhấn vào bài viết, app mở link gốc bằng browser bên ngoài.

## Core Flow

### 1. Chọn Country

Người dùng chọn quốc gia muốn đọc tin.

Ví dụ:

- Việt Nam
- Úc
- Mỹ
- Canada

App có thể auto-suggest country theo device region hoặc locale, nhưng người dùng vẫn phải có quyền đổi thủ công.

### 2. Chọn Language

Sau khi chọn country, app chọn language mặc định tương ứng.

Ví dụ:

- Việt Nam -> Tiếng Việt
- Úc -> English
- Canada -> English hoặc French

Với các quốc gia có nhiều ngôn ngữ, app nên cho người dùng chọn language riêng.

### 3. Hiển Thị News Providers

App hiển thị danh sách news providers/sources theo country và language đã chọn.

Ví dụ với Việt Nam:

- VnExpress
- Tuổi Trẻ
- Thanh Niên
- Dân Trí
- VietnamNet
- Lao Động
- Người Lao Động

Mỗi provider nên có:

- Logo
- Tên provider
- Mô tả ngắn
- Danh sách category hỗ trợ
- Trạng thái recommended nếu có

### 4. Chọn Provider Muốn Follow

Người dùng chọn các provider muốn theo dõi.

Các action nên có:

- Select all recommended
- Choose manually
- Skip for now

Nếu user chọn Skip for now, app nên dùng danh sách provider recommended mặc định để màn hình chính có dữ liệu ngay.

## Home Screen

Màn hình chính là một TabView gồm các tab sau:

### Sites

Chỉ hiển thị các provider mà user đã follow.

Nếu user chưa follow provider nào:

- Hiển thị empty state
- Có nút Add sources

Mỗi provider item nên có:

- Logo
- Tên provider
- Số category nếu có
- Action unfollow hoặc more menu

Khi nhấn vào provider, app mở màn Provider Detail.

### Feed

Hiển thị feed tổng hợp từ các provider user đã follow.

Feed có thể trộn bài viết từ nhiều provider và sắp xếp theo:

- Thời gian mới nhất
- Ranking nội bộ
- Hoặc kết hợp freshness + priority provider

Nếu user chưa follow provider nào, tab này hiển thị empty state và nút Add sources.

### Latest

Hiển thị tin mới nhất từ các provider đã follow.

Sort mặc định:

```text
publishedAt desc
```

Tab này nên ưu tiên tính chính xác thời gian hơn ranking.

### Trending

Hiển thị tin nổi bật từ các provider đã follow.

Trong MVP, nếu chưa có thuật toán trending thật, có thể dùng fallback:

- Bài mới từ các provider recommended
- Bài thuộc category nổi bật
- Bài có keyword đang hot
- Hoặc lấy từ Latest

### Saved

Hiển thị các bài viết user đã bookmark.

Saved article nên độc lập với provider follow state. Nếu user unfollow provider, các bài đã save từ provider đó vẫn nên được giữ lại.

## Provider Detail

Khi user nhấn vào một provider trong tab Sites, app mở Provider Detail.

Provider Detail gồm:

- Header provider
- Logo
- Tên provider
- Country
- Language
- Nút follow/unfollow
- Dynamic category tabs

Category tabs phụ thuộc vào từng provider. Không ép tất cả provider dùng chung một bộ category.

Ví dụ category:

- Latest
- World
- Business
- Sports
- Tech
- Entertainment
- Lifestyle
- Health
- Education

Nếu provider không có category riêng, app fallback về tab Latest.

## Article Behavior

Khi user nhấn vào bài viết:

- App mở link gốc bằng browser bên ngoài
- Không cần màn article detail trong MVP

Article card nên có các action nhanh:

- Bookmark
- Share
- Open source

## Manage Sources

Vì tab Sites chỉ hiển thị provider đã follow, app cần một màn riêng để thêm hoặc bỏ follow provider.

Manage Sources có thể mở từ:

- Nút Add sources trong tab Sites
- Settings
- Empty state ở Feed hoặc Latest

Màn Manage Sources gồm:

- Danh sách tất cả provider theo country catalog hiện tại
- Search provider
- Checkbox hoặc toggle follow/unfollow
- Select recommended
- Unselect all

Nếu user bỏ follow toàn bộ provider, app nên cảnh báo hoặc hiển thị empty state rõ ràng.

## Settings

Settings nên có:

- Đổi country
- Đổi language
- Manage sources
- Dark mode
- Clear cache
- App version

Khi đổi country hoặc language, app cần reload lại danh sách provider và feed tương ứng.

## Data Model

### Country

```text
id
name
code
defaultLanguageCode
supportedLanguageCodes
```

### Language

```text
code
name
nativeName
```

### Provider

```text
id
countryCode
languageCode
name
description
logoUrl
websiteUrl
isRecommended
categories
```

### ProviderCategory

```text
id
providerId
name
slug
feedUrl
sortOrder
```

### Article

```text
id
providerId
categoryId
title
summary
imageUrl
sourceUrl
publishedAt
author
```

### UserPreference

```text
selectedCountryCode
selectedLanguageCode
followedProviderIds
```

### SavedArticle

```text
articleId
providerId
title
summary
imageUrl
sourceUrl
publishedAt
savedAt
```

## MVP Scope

MVP nên gồm:

1. Onboarding chọn country
2. Chọn language
3. Chọn provider muốn follow
4. Home TabView: Sites, Feed, Latest, Trending, Saved
5. Provider Detail với dynamic category tabs
6. Mở bài viết bằng browser ngoài
7. Bookmark bài viết
8. Manage Sources
9. Settings cơ bản

## Later Features

Các tính năng có thể thêm sau MVP:

- Push notification theo provider hoặc topic
- Offline reading
- Multi-country follow
- Search article
- Search provider
- Remove duplicate articles giữa nhiều provider
- Personalized feed theo hành vi đọc
- Translate title hoặc summary
- In-app browser/WebView
- Ads hoặc in-app purchase

## Ghi Chú Về Nội Dung Và Bản Quyền

App nên dùng RSS/API/link hợp lệ từ provider.

Không nên scrape hoặc lưu lại toàn bộ nội dung bài viết nếu không có quyền. MVP chỉ nên lưu metadata cần thiết như title, summary, image, source URL và published time. Khi user muốn đọc đầy đủ, app mở bài viết trên website gốc.

## Technical Data Definition

### Provider Catalog Do App Control

Khi user chọn một country, app không tự động lấy toàn bộ website tin tức của country đó từ internet. App chỉ hiển thị danh sách provider nằm trong provider catalog do mình control.

Lý do:

- Mình kiểm soát được provider nào có RSS hợp lệ
- Mình kiểm soát được category nào fetch được dữ liệu
- Tránh hiển thị provider không có nguồn tin ổn định
- Dễ debug khi RSS lỗi hoặc provider đổi feed URL
- Dễ migrate sang backend aggregator sau này

Flow:

```text
User chọn country
-> App đọc provider catalog theo country và primary catalog language code
-> App show list provider đã được mình approve
-> User chọn provider muốn follow
-> App chỉ fetch RSS từ provider/category có trong catalog
```

Ví dụ provider catalog cho Việt Nam:

```json
{
  "countryCode": "VN",
  "languageCode": "vi",
  "providers": [
    {
      "id": "vnexpress",
      "name": "VnExpress",
      "logoUrl": "https://example.com/logos/vnexpress.png",
      "websiteUrl": "https://vnexpress.net",
      "isRecommended": true,
      "categories": [
        {
          "id": "latest",
          "name": "Latest",
          "rssUrl": "https://vnexpress.net/rss/tin-moi-nhat.rss"
        },
        {
          "id": "business",
          "name": "Business",
          "rssUrl": "https://vnexpress.net/rss/kinh-doanh.rss"
        }
      ]
    }
  ]
}
```

Provider catalog có thể bắt đầu bằng local JSON bundled trong app. Sau này nên hỗ trợ remote JSON để sửa provider hoặc RSS URL mà không cần release app mới.

### Article Data Contract

Mỗi bài tin trong app chỉ cần metadata tối thiểu:

```text
imageUrl
title
description
publishedAt
sourceUrl
providerId
categoryId
```

Trong UI, article card hiển thị:

- Hình ảnh
- Title
- Description ngắn
- Thời gian đăng
- Tên provider nếu cần

Khi user nhấn vào bài viết:

```text
App mở sourceUrl bằng external browser
```

App không cần lấy hoặc lưu full article content trong MVP.

### RSS To Article Mapping

Khi fetch RSS, app parse từng RSS item thành Article.

Mapping cơ bản:

```text
RSS item title -> Article.title
RSS item description -> Article.description
RSS item pubDate -> Article.publishedAt
RSS item link -> Article.sourceUrl
RSS item image/media/enclosure -> Article.imageUrl
Provider hiện tại -> Article.providerId
Category hiện tại -> Article.categoryId
```

Nếu RSS không có image:

- Thử extract image từ HTML trong description
- Nếu vẫn không có, dùng placeholder hoặc layout article không ảnh

Nếu RSS không có description:

- Dùng empty string
- Hoặc fallback bằng title ngắn hơn nếu UI cần

Nếu RSS không có publishedAt:

- Dùng thời điểm fetch làm fallback
- Nhưng nên đánh dấu source time là estimated nếu sau này cần độ chính xác cao hơn

### Boundary Quan Trọng

App chỉ control:

- Country nào được support
- Provider nào được show
- Category nào được fetch
- RSS URL nào được dùng
- Cách parse và normalize dữ liệu

Provider control:

- Khi nào có bài mới
- Nội dung title/description
- Ảnh có trong RSS hay không
- Link bài viết gốc
- Thời gian đăng nếu RSS có cung cấp
