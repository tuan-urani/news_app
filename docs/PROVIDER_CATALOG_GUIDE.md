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
- Home Trend ưu tiên category `trend`; nếu provider không có `trend`, app fallback sang `latest` để tránh tab Trend bị trống ở country không có most-read RSS ổn định.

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
- Chỉ thêm `trend` khi có most-read/trending RSS thật và ổn định. Nếu không có, để app fallback sang `latest`.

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

## Current United Kingdom Catalog Validation

Validated RSS categories:

- BBC News: latest, uk, world, business, tech, entertainment, sports
- The Guardian: latest, uk, world, business, sports, entertainment
- Sky News: latest, uk, world, business, politics, tech
- The Independent: latest, world, business, sports

## Current Canada Catalog Validation

Validated RSS categories:

- CBC News: latest, canada, world, politics, business, health, sports, tech
- Global News: latest, canada, world, politics, business, health, sports, entertainment
- National Post: latest, canada, world, business, sports, entertainment

Note:

- CTV News endpoints tested during this pass returned 404 pages, so they were not added.

## Current Australia Catalog Validation

Validated RSS categories:

- ABC News Australia: latest, australia
- SBS News: latest, australia, world
- The Guardian Australia: latest, world, business, tech, sports, entertainment
- news.com.au: latest, world, business, sports, entertainment
- The Sydney Morning Herald: latest, australia, world, business, sports

## Current Germany Catalog Validation

Validated RSS categories:

- Tagesschau: latest, germany, world, business, sports, science
- DER SPIEGEL: latest, politics, business, tech, sports
- DIE ZEIT: latest, politics, business, tech
- Deutsche Welle: latest

## Current France Catalog Validation

Validated RSS categories:

- Le Monde: latest, world, politics, business, sports, entertainment
- France 24: latest, france, business, sports
- Le Figaro: latest, world, business

Note:

- RFI endpoints tested during this pass did not return RSS content, so they were not added.

## Current Japan Catalog Validation

Validated RSS categories:

- NHK News: latest, society, politics, business, world, science
- The Asahi Shimbun: latest, society, world, business
- The Japan Times: latest

Note:

- Japan Today endpoints tested during this pass did not return content.
- The Japan Times category feeds tested during this pass were blocked by an HTML challenge, so only the main RSS feed was added.

## Current South Korea Catalog Validation

Validated RSS categories:

- Yonhap News Agency: latest, korea, sports, entertainment
- KBS World: latest, korea, politics, business, entertainment
- BusinessKorea: latest, business, tech

Note:

- Korea Herald and Korea JoongAng Daily endpoints tested during this pass did not return RSS items.
- Korea Times endpoints were inconsistent during validation, so they were not added.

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
