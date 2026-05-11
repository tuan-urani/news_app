# Architecture

## Overview

App dùng kiến trúc phân lớp để tách UI khỏi nguồn dữ liệu RSS. Mục tiêu là MVP fetch RSS trực tiếp trên app, nhưng sau này có thể chuyển sang backend aggregator bằng cách thay data source.

```text
UI
-> BLoC/Cubit
-> Repository
-> API / Local Storage / RSS
```

Project hiện tại dùng Flutter với `lib/src` structure, GetX routing, `flutter_bloc`, Dio/Retrofit và DI graph.

## Layers

### Presentation Layer

Chứa screen, widget và UI state rendering.

Ví dụ:

```text
lib/src/ui/onboarding
lib/src/ui/home
lib/src/ui/providers
lib/src/ui/saved
lib/src/ui/settings
```

Presentation không được:

- Parse RSS.
- Gọi HTTP RSS trực tiếp.
- Biết RSS XML structure.
- Quyết định provider nào hợp lệ.

Presentation chỉ gọi BLoC/Cubit.

### Application/State Layer

Chứa state management và use case orchestration.

Ví dụ:

```text
OnboardingBloc hoặc OnboardingCubit
HomeBloc hoặc HomeCubit
ProviderDetailBloc hoặc ProviderDetailCubit
SavedArticlesBloc hoặc SavedArticlesCubit
ManageSourcesBloc hoặc ManageSourcesCubit
```

Layer này gọi repository để lấy/lưu dữ liệu.

### Model Layer

Chứa model/entity dùng trong app.

Entities:

```text
Country
Language
Provider
ProviderCategory
Article
UserPreference
SavedArticle
```

Repository interfaces:

```text
CountryRepository
ProviderRepository
NewsRepository
SavedArticleRepository
UserPreferenceRepository
```

Model không phụ thuộc Flutter widget, RSS parser, HTTP client hoặc database cụ thể.

### Repository/Data Layer

Chứa implementation cụ thể.

Repositories:

```text
CountryRepositoryImpl
ProviderRepositoryImpl
NewsRepositoryImpl
SavedArticleRepositoryImpl
UserPreferenceRepositoryImpl
```

Data sources:

```text
LocalProviderCatalogDataSource
RssNewsDataSource
LocalArticleCacheDataSource
LocalUserPreferenceDataSource
LocalSavedArticleDataSource
```

Sau này thêm:

```text
RemoteProviderCatalogDataSource
ApiNewsDataSource
```

## Current Folder Structure

Project standard:

```text
lib/
  main.dart
  src/
    api/
    core/
      managers/
      model/
      repository/
    di/
    enums/
    extensions/
    helper/
    locale/
    ui/
      <feature>/
        binding/
        bloc/ hoặc interactor/
        components/
        <feature>_page.dart
      widgets/
      routing/
    utils/
assets/
  catalog/
```

Feature code mới nên theo layout:

```text
lib/src/ui/select_country/
  binding/
  bloc/
  components/
  select_country_page.dart

lib/src/ui/provider_detail/
  binding/
  bloc/
  components/
  provider_detail_page.dart
```

## Data Flow

### Feed

```text
Home Feed UI
-> HomeBloc/Cubit
-> NewsRepository.getFeed()
-> RssNewsDataSource.fetchFeeds()
-> RSS XML
-> RssArticleMapper
-> Article[]
-> LocalArticleCacheDataSource.save()
-> UI render
```

### Provider Detail

```text
Provider Detail UI
-> ProviderDetailBloc/Cubit
-> ProviderRepository.getProvider()
-> NewsRepository.getProviderArticles(providerId, categoryId)
-> RssNewsDataSource.fetchCategory()
-> Article[]
```

### Saved

```text
Article card bookmark action
-> SavedArticlesBloc/Cubit
-> SavedArticleRepository.save(article)
-> LocalSavedArticleDataSource
```

## Repository Contracts

### ProviderRepository

```text
getCountries()
getProviders(countryCode, languageCode)
getFollowedProviders()
followProvider(providerId)
unfollowProvider(providerId)
```

### NewsRepository

```text
getFeed(providerIds)
getLatest(providerIds)
getTrending(providerIds)
getProviderArticles(providerId, categoryId)
refreshProvider(providerId)
```

### SavedArticleRepository

```text
getSavedArticles()
saveArticle(article)
removeSavedArticle(articleId)
isSaved(articleId)
```

### UserPreferenceRepository

```text
getPreference()
setCountry(countryCode)
setCatalogLanguageCode(languageCode)
setFollowedProviders(providerIds)
clear()
```

## Migration To Backend

MVP:

```text
NewsRepositoryImpl -> RssNewsDataSource
```

Production:

```text
NewsRepositoryImpl -> ApiNewsDataSource
```

Nếu domain model và repository contract giữ ổn định, migration chủ yếu nằm trong data layer.

Backend API sau này nên trả về Article giống domain model:

```json
{
  "id": "string",
  "providerId": "vnexpress",
  "categoryId": "latest",
  "title": "string",
  "description": "string",
  "imageUrl": "string",
  "sourceUrl": "string",
  "publishedAt": "2026-05-09T10:00:00Z"
}
```

## Rules

- UI không gọi RSS URL trực tiếp.
- UI không parse XML.
- UI không gọi repository trực tiếp, đi qua BLoC/Cubit của feature.
- Provider catalog là source of truth cho provider/category/RSS URL.
- Article chỉ là metadata trong MVP.
- External browser là reader chính cho full article.
- Local cache không thay thế source gốc, chỉ giúp app load nhanh và fallback khi offline.
