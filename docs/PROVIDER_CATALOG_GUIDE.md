# Provider Catalog Guide

## Purpose

Provider catalog là danh sách country, primary catalog language code, provider, category và RSS URL mà app support.

Catalog là điểm mình control để đảm bảo app chỉ show provider có nguồn RSS hợp lệ.

## Rules

- Không auto-discover provider từ internet trong MVP.
- Chỉ add provider sau khi RSS URL fetch được.
- Mỗi provider nên có ít nhất một category `latest`.
- Category nào không có RSS ổn định thì không đưa vào catalog.
- Nếu provider đổi RSS URL, update catalog.
- App phải support provider có ít category hoặc chỉ có latest.
- Mỗi country chỉ có một primary catalog language code. Onboarding không cho user chọn language riêng.
- Trong product hiện tại, `defaultLanguageCode` nên khớp với country code viết thường, ví dụ `VN -> vn`.

## Countries File

`assets/catalog/countries.json`

```json
{
  "countries": [
    {
      "code": "VN",
      "name": "Vietnam",
      "nativeName": "Việt Nam",
      "defaultLanguageCode": "vn",
      "supportedLanguageCodes": ["vn"]
    },
    {
      "code": "AU",
      "name": "Australia",
      "nativeName": "Australia",
      "defaultLanguageCode": "au",
      "supportedLanguageCodes": ["au"]
    }
  ]
}
```

## Providers File

Naming:

```text
assets/catalog/providers_{countryCodeLower}_{languageCode}.json
```

Examples:

```text
assets/catalog/providers_vn_vn.json
assets/catalog/providers_au_au.json
```

Shape:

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
          "rssUrl": "https://vnexpress.net/rss/tin-moi-nhat.rss",
          "sortOrder": 0
        },
        {
          "id": "business",
          "name": "Business",
          "rssUrl": "https://vnexpress.net/rss/kinh-doanh.rss",
          "sortOrder": 1
        }
      ]
    }
  ]
}
```

## Provider Fields

```text
id: stable unique id
name: display name
description: short provider description
logoUrl: remote or bundled logo
websiteUrl: provider homepage
isRecommended: selected by default when user skips
categories: RSS categories supported by this provider
```

## Category Fields

```text
id: stable unique id inside provider
name: display name
rssUrl: RSS feed URL
sortOrder: tab order
```

## Category Naming

Nên dùng category id tiếng Anh ổn định:

```text
latest
world
business
sports
tech
entertainment
lifestyle
health
education
```

Display name có thể viết theo primary catalog language code của country.

## Validation Checklist

Trước khi add provider:

- [ ] RSS URL mở được.
- [ ] RSS có item.
- [ ] Item có title.
- [ ] Item có link.
- [ ] Item có pubDate hoặc field thời gian tương đương.
- [ ] Description có thể parse được hoặc chấp nhận empty.
- [ ] Image có thể lấy được hoặc chấp nhận no-image state.
- [ ] Link article mở được bằng browser.

## MVP Provider Strategy

Bắt đầu nhỏ:

- Add ít provider nhưng RSS ổn định.
- Add ít category nhưng chắc chắn có dữ liệu.
- Ưu tiên `latest` trước.
- Sau đó thêm business, sports, tech, entertainment nếu RSS ổn.

## Current Vietnam Catalog Validation

Validated RSS categories:

- VnExpress: latest, world, business, sports, tech, entertainment
- Tuổi Trẻ: latest, world, business, sports, tech, entertainment
- Thanh Niên: latest, world, business, sports, tech, entertainment
- Dân Trí: latest, world, business, sports, tech, entertainment

Note:

- VnExpress tech uses `https://vnexpress.net/rss/khoa-hoc-cong-nghe.rss`.
- `https://vnexpress.net/rss/so-hoa.rss` was removed because it did not return valid RSS items during validation.

## Current United States Catalog Validation

Validated RSS categories:

- NPR: latest, us, world, business, sports, tech, health, science, culture
- The New York Times: latest, us, world, business, tech, entertainment, trend
- ABC News: latest, us, world, business, tech, health, entertainment, sports
- Fox News: latest, us, world, politics, health, sports, tech, entertainment, lifestyle
- CNBC: latest, us, world, business, tech

Notes:

- CNN RSS endpoints were skipped because the validated feeds only worked over HTTP, not HTTPS.
- AP News and Reuters endpoints tested during this pass did not return RSS items, so they were not added.
- ABC News most-read endpoint was skipped because it did not return RSS items during validation.

## Remote Catalog Later

Sau MVP có thể thêm remote catalog:

```text
App load bundled catalog
-> App fetch remote catalog
-> Validate version
-> Cache remote catalog
-> Use remote catalog if valid
```

Nếu remote catalog lỗi, app fallback về bundled catalog.
