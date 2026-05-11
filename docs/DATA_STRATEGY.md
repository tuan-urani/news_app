# Data Strategy

## Data Groups

App có hai nhóm dữ liệu chính:

1. User local data
2. Public news/provider data

## User Local Data

Vì app không login, toàn bộ dữ liệu cá nhân lưu trên thiết bị.

Bao gồm:

- Selected country
- Selected primary catalog language code
- Followed providers
- Saved/bookmarked articles
- App settings
- Cached article metadata
- Last sync time

Storage đề xuất:

```text
shared_preferences: setting nhỏ
local database: saved articles, article cache, provider cache
```

## Provider Catalog

Provider catalog là dữ liệu do mình control.

Khi user chọn country, app tự chọn primary catalog language code của country đó và chỉ hiển thị provider có trong catalog. Đây là điểm quan trọng vì mình chỉ nên show provider có RSS ổn định và hợp lệ.

Catalog cần trả lời:

- Country nào app support?
- Country đó dùng primary catalog language code nào?
- Country đó có provider nào?
- Provider đó có category nào?
- Category đó fetch RSS URL nào?

## Catalog File Shape

Ví dụ:

```json
{
  "countryCode": "VN",
  "languageCode": "vn",
  "providers": [
    {
      "id": "vnexpress",
      "name": "VnExpress",
      "description": "Tin tức Việt Nam và thế giới",
      "logoUrl": "https://example.com/logos/vnexpress.png",
      "websiteUrl": "https://vnexpress.net",
      "isRecommended": true,
      "categories": [
        {
          "id": "latest",
          "name": "Latest",
          "rssUrl": "https://vnexpress.net/rss/tin-moi-nhat.rss"
        }
      ]
    }
  ]
}
```

## Article Contract

Article trong app chỉ cần metadata:

```text
id
providerId
categoryId
title
description
imageUrl
sourceUrl
publishedAt
author
fetchedAt
```

UI article card cần tối thiểu:

- imageUrl
- title
- description
- publishedAt

Khi user muốn đọc full:

```text
open sourceUrl in external browser
```

## RSS Mapping

Mapping RSS sang Article:

```text
item.title -> title
item.description -> description
item.link -> sourceUrl
item.pubDate -> publishedAt
item.author -> author
item.media/enclosure/image in description -> imageUrl
current provider -> providerId
current category -> categoryId
```

## Fallback Rules

### Missing Image

Thứ tự xử lý:

1. Lấy từ media namespace nếu có.
2. Lấy từ enclosure nếu có.
3. Extract ảnh đầu tiên từ HTML description.
4. Dùng placeholder hoặc layout không ảnh.

### Missing Description

Thứ tự xử lý:

1. Dùng RSS description.
2. Dùng content snippet nếu feed có.
3. Dùng empty string.

### Missing Published Time

Thứ tự xử lý:

1. Dùng pubDate.
2. Dùng updated/published nếu là Atom feed.
3. Dùng fetchedAt làm fallback.

## Dedupe Rules

MVP dedupe đơn giản:

1. Nếu `sourceUrl` giống nhau thì xem là cùng bài.
2. Nếu URL khác nhưng normalized title giống nhau thì có thể xem là trùng.

Normalized title:

```text
lowercase
trim
remove repeated whitespace
remove punctuation đơn giản
```

Server sau này có thể dedupe tốt hơn bằng title similarity, canonical URL và provider grouping.

## Cache Strategy

Cache article metadata để:

- App load nhanh hơn.
- Có fallback khi network lỗi.
- Tránh fetch lại quá thường xuyên.

TTL đề xuất:

```text
Feed: 5-15 phút
Provider category: 10-30 phút
Saved articles: không expire
Provider catalog local: bundled fallback
Remote provider catalog: 24 giờ nếu có
```

Current implementation:

- RSS article cache is stored in `SharedPreferences`.
- Cache key is derived from RSS URL.
- Cache TTL is 15 minutes.
- Home/Sites loads only preference, saved articles, and provider catalog.
- Feed, Latest, and Trending lazy-fetch RSS only when the user opens those tabs.
- Feed, Latest, and Trending reuse the same latest RSS result in memory.
- Normal article loads use cache when it is fresh.
- Pull-to-refresh forces a fresh RSS request.
- Pull-to-refresh on Sites only reloads provider metadata.
- Pull-to-refresh on Saved only reloads saved local articles.
- If RSS/network parsing fails, app falls back to stale cache when available.
- Settings includes a Clear article cache action.

## Fetch Strategy

Không fetch toàn bộ category của toàn bộ provider cùng lúc.

MVP nên:

- Feed: fetch latest RSS của các provider đã follow.
- Latest: fetch latest RSS của các provider đã follow.
- Provider Detail: chỉ fetch category tab đang mở.
- Pull to refresh: force refresh tab hiện tại.

Giới hạn request:

- Fetch song song có limit.
- Timeout rõ ràng.
- Nếu một provider lỗi thì không làm hỏng toàn bộ feed.

## Data Ownership Boundary

App control:

- Supported countries.
- Primary catalog language code per country.
- Approved providers.
- Provider categories.
- RSS URL.
- Parser và normalize logic.
- Cache local.

Provider control:

- Bài mới xuất hiện khi nào.
- Title.
- Description.
- Image trong RSS.
- Published time.
- Link gốc.

## Future Backend Migration

Khi có backend:

- Backend fetch RSS thay app.
- Backend lưu article normalized.
- Backend xử lý dedupe/trending.
- App gọi API JSON.

Giữ nguyên:

- Domain Article model.
- Provider model.
- User local preferences.
- Saved articles local.

Thay đổi chính:

```text
RssNewsDataSource -> ApiNewsDataSource
```
