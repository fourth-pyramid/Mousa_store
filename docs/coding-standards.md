# Mousa Store — Unified Coding Standards & Layer Blueprints

This document defines the **single canonical way** to write every layer in Mousa Store — **Entities, Models, Remote & Local DataSources, Repositories, UseCases, Blocs, Events, States, Pages, and Views** — based on **Flutter & Dart 3 best practices**.

> **Adoption Rule**: Every new feature, screen, or refactor **must** follow these blueprints verbatim (differing only in domain logic). Existing legacy modules that predate this guide should be migrated incrementally whenever touched.

---

## 0. Architectural Conventions & Dart 3 Rules

| Layer | File Path Pattern | Class Modifier | Output / Contract | Never Does |
| :--- | :--- | :--- | :--- | :--- |
| **Entity** | `domain/entities/<name>.dart` | `@freezed abstract class` | Pure immutable domain object | Imports Flutter/Dio or defines `fromJson`/`toJson` |
| **Model (DTO)** | `data/models/<name>_model.dart` | `final class` (or `@freezed`) | `fromJson`, `toJson`, `toEntity()`, `fromEntity()` | Leaks into Presentation widgets/states |
| **Remote DataSource** | `data/datasources/<f>_remote_data_source.dart` | `abstract interface class` + `final class ...Impl` | `Future<Model>` / `Future<List<Model>>` | Returns raw `Map`/`Response`, catches into `Either`, or holds UI strings |
| **Local DataSource** | `data/datasources/<f>_local_data_source.dart` | `abstract interface class` + `final class ...Impl` | `Future<Model?>`, `save(...)`, `clear()` | Mixes remote HTTP calls or swallows corruption silently |
| **Repository** | `domain/repositories/<f>_repository.dart` + `data/repositories/<f>_repository_impl.dart` | `abstract interface class` + `final class ...Impl` | `Future<Either<Failure, Entity>>` | Throws uncaught exceptions up to UseCases/Blocs |
| **UseCase** | `domain/usecases/<verb>_<noun>_use_case.dart` | `final class` | `Future<Either<Failure, T>> call(...)` | Imports Flutter/Bloc or bypasses Repository |
| **Event** | `presentation/bloc/<f>_event.dart` | `@freezed sealed class` | Past-tense user/system intent | Holds `BuildContext` or mutable controllers |
| **State** | `presentation/bloc/<f>_state.dart` | `@freezed abstract class` | Single immutable state with `RequestStatus` | Loses loaded data during refresh/error/pagination |
| **Bloc** | `presentation/bloc/<f>_bloc.dart` | `final class ... extends Bloc` | `emit(state.copyWith(...))` via `Either.fold` | Imports `BuildContext`, triggers SnackBars/Navigation, or calls DataSources |
| **Page** | `presentation/pages/<f>_page.dart` | `class ... extends StatelessWidget` | Provides Bloc + `BlocListener` side effects | Contains heavy scrollable layout markup |
| **View** | `presentation/pages/<f>_view.dart` | `class ... extends StatelessWidget` (or `StatefulWidget` for `ScrollController`) | Pure UI using `CustomScrollView` + Slivers + `BlocSelector` | Calls `getIt`, uses `ListView`/`GridView`, or uses `_buildX()` helper methods |

### Shared Result Alias (with `fpdart`)
Use `Either<Failure, T>` from `package:fpdart/fpdart.dart` and `Failure` from `package:mousa_store/core/errors/failures.dart` across Domain & Data boundaries:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
```

---

## 1. Entity (`domain/entities/<name>.dart`)

### Best Practices
- **Pure Dart only** — zero Flutter, Dio, or serialization (`fromJson`/`toJson`) imports.
- Immutable with `@Freezed(toJson: false, fromJson: false)` so equality, `copyWith`, and `toString` are generated automatically.
- Expose only **domain-computed getters** (e.g., `hasDiscount`, `discountedPrice`), never formatting tied to `BuildContext`.

### Canonical Template

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_item.freezed.dart';

@Freezed(toJson: false, fromJson: false)
abstract class ProductItem with _$ProductItem {
  const ProductItem._();

  const factory ProductItem({
    required int id,
    required String name,
    required double price,
    required String imageUrl,
    @Default(0) int discountPercent,
    @Default(true) bool inStock,
  }) = _ProductItem;

  bool get hasDiscount => discountPercent > 0;

  double get finalPrice =>
      hasDiscount ? price - (price * discountPercent / 100) : price;
}
```

---

## 2. Model / DTO (`data/models/<name>_model.dart`)

### Best Practices
- Lives strictly in `data/models/` and represents the **wire / storage contract**.
- **Never** alias `typedef FooModel = Foo;` in new features — keep API schema changes isolated from Domain Entities.
- Parse all numeric fields defensively with `JsonParsers` (`lib/core/utils/json_parsers.dart`) so backend string-vs-number inconsistencies never crash decoding.
- Provide `toEntity()` (and `factory ...Model.fromEntity(...)` when persisting/sending entities).

### Canonical Template

```dart
import 'package:mousa_store/core/utils/json_parsers.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';

final class ProductItemModel {
  const ProductItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.imagePath,
    required this.discountPercent,
    required this.inStock,
  });

  factory ProductItemModel.fromJson(Map<String, dynamic> json) =>
      ProductItemModel(
        id: JsonParsers.toInt(json['id']),
        name: (json['name'] as String? ?? '').trim(),
        price: JsonParsers.toDouble(json['price']),
        imagePath: (json['image_path'] as String? ?? '').trim(),
        discountPercent: JsonParsers.toInt(json['discount_percent']),
        inStock: json['in_stock'] as bool? ?? true,
      );

  factory ProductItemModel.fromEntity(ProductItem entity) => ProductItemModel(
    id: entity.id,
    name: entity.name,
    price: entity.price,
    imagePath: entity.imageUrl,
    discountPercent: entity.discountPercent,
    inStock: entity.inStock,
  );

  final int id;
  final String name;
  final double price;
  final String imagePath;
  final int discountPercent;
  final bool inStock;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'price': price,
    'image_path': imagePath,
    'discount_percent': discountPercent,
    'in_stock': inStock,
  };

  ProductItem toEntity() => ProductItem(
    id: id,
    name: name,
    price: price,
    imageUrl: imagePath,
    discountPercent: discountPercent,
    inStock: inStock,
  );
}
```

---

## 3. Remote Data Source (`data/datasources/<feature>_remote_data_source.dart`)

### Best Practices
- Declare an `abstract interface class` contract and a `final class ...Impl implements ...` implementation.
- Accept optional `CancelToken? cancelToken` on GET/search requests so Blocs can cancel obsolete in-flight requests.
- Validate response envelopes (`success` / `data` types) explicitly; return strongly typed `Model` objects (never raw `Map` or `Response`).
- Let `CustomDioError` propagate (or throw a typed `FormatException` / `ServerException` on malformed payload) — **never** swallow errors into empty lists when the API returned an error.
- Log diagnostics via `AppLogger.debug(...)` only; never use `print`.

### Canonical Template

```dart
import 'package:dio/dio.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/features/catalog/data/models/product_item_model.dart';

abstract interface class CatalogRemoteDataSource {
  Future<List<ProductItemModel>> fetchItems({
    required int page,
    CancelToken? cancelToken,
  });
}

final class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  const CatalogRemoteDataSourceImpl();

  @override
  Future<List<ProductItemModel>> fetchItems({
    required int page,
    CancelToken? cancelToken,
  }) async {
    final response = await DioHelper.getData(
      url: 'products',
      query: {'page': page},
      cancelToken: cancelToken,
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Unexpected catalog response format');
    }

    final rawList = body['data'];
    if (rawList is! List) return const [];

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ProductItemModel.fromJson)
        .toList(growable: false);
  }
}
```

---

## 4. Local Data Source (`data/datasources/<feature>_local_data_source.dart`)

### Best Practices
- Declare an `abstract interface class` contract and a `final class ...Impl implements ...` implementation.
- Choose the right backing store:
  - **Sensitive data** (tokens, user PII) → `FlutterSecureStorage` / `CacheHelper`.
  - **Persistent non-sensitive cache** (guest cart, recent searches, prefs) → `SharedPreferences`.
  - **Fast session-scoped read cache** (catalog lists, banners, categories) → `TtlCache<T>` keyed by `CacheHelper.catalogCacheKey`.
- Handle corrupt local JSON defensively: clear the corrupt key and return `null` (or throw a typed cache exception) so the app self-heals instead of crashing on startup.
- Always expose a `clear()` / `invalidate()` method for logout and pull-to-refresh.

### Canonical Template

```dart
import 'dart:convert';

import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/utils/app_logger.dart';
import 'package:mousa_store/features/catalog/data/models/product_item_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class CatalogLocalDataSource {
  Future<List<ProductItemModel>?> getCachedItems();
  Future<void> cacheItems(List<ProductItemModel> items);
  Future<void> clearCache();
}

final class CatalogLocalDataSourceImpl implements CatalogLocalDataSource {
  CatalogLocalDataSourceImpl({required SharedPreferences prefs})
    : _prefs = prefs;

  final SharedPreferences _prefs;

  String get _storageKey => 'catalog_items_${CacheHelper.catalogCacheKey}';

  @override
  Future<List<ProductItemModel>?> getCachedItems() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        await clearCache();
        return null;
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ProductItemModel.fromJson)
          .toList(growable: false);
    } on Object catch (e) {
      AppLogger.debug('CatalogLocalDataSource corrupted cache cleared: $e');
      await clearCache();
      return null;
    }
  }

  @override
  Future<void> cacheItems(List<ProductItemModel> items) async {
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
  }

  @override
  Future<void> clearCache() async {
    await _prefs.remove(_storageKey);
  }
}
```

---

## 5. Repository (`domain/repositories/` & `data/repositories/`)

### Best Practices
- **Single Source of Truth**: Coordinates Remote + Local DataSources (and `TtlCache` when applicable).
- **The Boundary of Error Translation**: Every exception is caught here (`on CustomDioError`, `on FormatException`, `on Object`) and converted into a typed `Failure` wrapped in `Left(...)`. Success is converted from `Model` → `Entity` and wrapped in `Right(...)`.
- Never let raw `DioException` or `CustomDioError` cross into Domain or Presentation.

### Canonical Template — Contract (`domain/repositories/catalog_repository.dart`)

```dart
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';

abstract interface class CatalogRepository {
  Future<Either<Failure, List<ProductItem>>> getItems({
    required int page,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  });

  Future<void> invalidateCache();
}
```

### Canonical Template — Implementation (`data/repositories/catalog_repository_impl.dart`)

```dart
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/core/service/cache_helper.dart';
import 'package:mousa_store/core/service/dio_helper.dart';
import 'package:mousa_store/core/service/ttl_cache.dart';
import 'package:mousa_store/features/catalog/data/datasources/catalog_local_data_source.dart';
import 'package:mousa_store/features/catalog/data/datasources/catalog_remote_data_source.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';
import 'package:mousa_store/features/catalog/domain/repositories/catalog_repository.dart';

final class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl({
    required CatalogRemoteDataSource remoteDataSource,
    required CatalogLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final CatalogRemoteDataSource _remoteDataSource;
  final CatalogLocalDataSource _localDataSource;
  final TtlCache<List<ProductItem>> _memoryCache = TtlCache();

  @override
  Future<Either<Failure, List<ProductItem>>> getItems({
    required int page,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) async {
    try {
      if (page == 1 && !forceRefresh) {
        final items = await _memoryCache.get(
          CacheHelper.catalogCacheKey,
          () async {
            final models = await _remoteDataSource.fetchItems(
              page: 1,
              cancelToken: cancelToken,
            );
            await _localDataSource.cacheItems(models);
            return models.map((m) => m.toEntity()).toList(growable: false);
          },
        );
        return Right(items);
      }

      final models = await _remoteDataSource.fetchItems(
        page: page,
        cancelToken: cancelToken,
      );
      final entities = models.map((m) => m.toEntity()).toList(growable: false);

      if (page == 1) {
        _memoryCache.clear();
        await _localDataSource.cacheItems(models);
      }
      return Right(entities);
    } on CustomDioError catch (e) {
      if (page == 1) {
        final cached = await _localDataSource.getCachedItems();
        if (cached != null && cached.isNotEmpty) {
          return Right(cached.map((m) => m.toEntity()).toList(growable: false));
        }
      }
      return Left(_mapDioErrorToFailure(e));
    } on Object catch (e) {
      return Left(Failure.unknown(e.toString()));
    }
  }

  @override
  Future<void> invalidateCache() async {
    _memoryCache.clear();
    await _localDataSource.clearCache();
  }

  Failure _mapDioErrorToFailure(CustomDioError error) {
    final type = error.originalException.type;
    if (type == DioExceptionType.connectionError ||
        type == DioExceptionType.connectionTimeout ||
        type == DioExceptionType.receiveTimeout ||
        type == DioExceptionType.sendTimeout) {
      return Failure.network(error.message);
    }
    if (error.statusCode == 401 || error.statusCode == 403) {
      return Failure.auth(error.message);
    }
    if (error.statusCode == 422) {
      return Failure.validation(error.message);
    }
    return Failure.server(error.message, error.statusCode);
  }
}
```

---

## 6. Use Case (`domain/usecases/<verb>_<noun>_use_case.dart`)

### Best Practices
- One focused business action per class (`GetCatalogItemsUseCase`, `AddToCartUseCase`, `PlaceOrderUseCase`).
- Expose a single `call(...)` method returning `Future<Either<Failure, T>>`.
- Keep UseCases stateless and `const`-constructible so they register cleanly as `registerLazySingleton`.

### Canonical Template

```dart
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';
import 'package:mousa_store/features/catalog/domain/repositories/catalog_repository.dart';

final class GetCatalogItemsUseCase {
  const GetCatalogItemsUseCase(this._repository);

  final CatalogRepository _repository;

  Future<Either<Failure, List<ProductItem>>> call({
    required int page,
    bool forceRefresh = false,
    CancelToken? cancelToken,
  }) => _repository.getItems(
    page: page,
    forceRefresh: forceRefresh,
    cancelToken: cancelToken,
  );
}
```

---

## 7. Events (`presentation/bloc/<feature>_event.dart`)

### Best Practices
- Use `@freezed sealed class <Feature>Event` for exhaustive pattern matching and value equality.
- Name events after **what happened** (past tense / user intent): `started`, `refreshed`, `loadMoreRequested`, `searchQueryChanged`, `itemRemoved` — **never** imperative method names like `setLoading` or `fetchApi`.
- Keep payloads primitive or immutable Domain Entities — never pass `BuildContext`, `TextEditingController`, or callbacks.

### Canonical Template

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog_event.freezed.dart';

@freezed
sealed class CatalogEvent with _$CatalogEvent {
  const factory CatalogEvent.started() = CatalogStarted;
  const factory CatalogEvent.refreshed() = CatalogRefreshed;
  const factory CatalogEvent.loadMoreRequested() = CatalogLoadMoreRequested;
}
```

---

## 8. States (`presentation/bloc/<feature>_state.dart`)

### Best Practices
- Prefer a **single immutable `@freezed` state class** with `RequestStatus` (over multiple union subclasses) so previously loaded items remain visible during pull-to-refresh, pagination, or transient action errors.
- Separate concerns cleanly:
  - `status` (`RequestStatus`) → primary screen load (`initial`, `loading`, `success`, `failure`).
  - `paginationStatus` (`RequestStatus`) → load-more footer state.
  - `actionStatus` (`RequestStatus`) → mutation feedback (add/edit/delete) when applicable.
  - `failure` (`Failure?`) → typed error object (UI reads `failure?.errorMessage`).
- Add clean computed getters (`isInitialLoading`, `isEmpty`, `canLoadMore`) to keep Views declarative and free of compound boolean logic.

### Canonical Template

```dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/errors/failures.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';

part 'catalog_state.freezed.dart';

@freezed
abstract class CatalogState with _$CatalogState {
  const CatalogState._();

  const factory CatalogState({
    @Default(RequestStatus.initial) RequestStatus status,
    @Default(RequestStatus.initial) RequestStatus paginationStatus,
    @Default(<ProductItem>[]) List<ProductItem> items,
    @Default(1) int currentPage,
    @Default(false) bool hasReachedMax,
    Failure? failure,
  }) = _CatalogState;

  bool get isInitialLoading =>
      (status == RequestStatus.initial || status == RequestStatus.loading) &&
      items.isEmpty;

  bool get isEmpty => status == RequestStatus.success && items.isEmpty;

  bool get isInitialFailure => status == RequestStatus.failure && items.isEmpty;

  bool get canLoadMore =>
      !hasReachedMax &&
      status == RequestStatus.success &&
      paginationStatus != RequestStatus.loading;
}
```

---

## 9. Bloc (`presentation/bloc/<feature>_bloc.dart`)

### Best Practices
- Declare `final class <Feature>Bloc extends Bloc<...>`.
- Inject **UseCases** via `required` named constructor parameters (never call `getIt` inside a Bloc!).
- Register private `_on<Event>` handlers; attach `transformer: droppable()` to pagination and submit events to prevent overlapping duplicate calls.
- Consume `Either<Failure, T>` with `result.fold(...)` — zero `try/catch` clutter in Blocs.
- Track and cancel `CancelToken`s / `KeyedDebouncer`s in `close()`.
- Never import `material_ui`, never hold `BuildContext`, and never add legacy wrapper methods (`fetchAllData()`) — Views dispatch Events directly via `context.read<CatalogBloc>().add(...)`.
- For very simple read-only or local UI state with no event concurrency needs (e.g., static policy page or filter toggle), use `SafeCubit<State>` (`lib/core/utils/safe_cubit.dart`).

### Canonical Template

```dart
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/catalog/domain/usecases/get_catalog_items_use_case.dart';
import 'package:mousa_store/features/catalog/presentation/bloc/catalog_event.dart';
import 'package:mousa_store/features/catalog/presentation/bloc/catalog_state.dart';

export 'catalog_event.dart';
export 'catalog_state.dart';

final class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({required GetCatalogItemsUseCase getCatalogItemsUseCase})
    : _getCatalogItems = getCatalogItemsUseCase,
      super(const CatalogState()) {
    on<CatalogStarted>(_onStarted);
    on<CatalogRefreshed>(_onRefreshed, transformer: droppable());
    on<CatalogLoadMoreRequested>(
      _onLoadMoreRequested,
      transformer: droppable(),
    );
  }

  final GetCatalogItemsUseCase _getCatalogItems;
  CancelToken? _cancelToken;

  Future<void> _onStarted(
    CatalogStarted event,
    Emitter<CatalogState> emit,
  ) async {
    emit(state.copyWith(status: RequestStatus.loading, failure: null));
    await _loadPage(page: 1, forceRefresh: false, emit: emit);
  }

  Future<void> _onRefreshed(
    CatalogRefreshed event,
    Emitter<CatalogState> emit,
  ) async {
    emit(state.copyWith(failure: null));
    await _loadPage(page: 1, forceRefresh: true, emit: emit);
  }

  Future<void> _onLoadMoreRequested(
    CatalogLoadMoreRequested event,
    Emitter<CatalogState> emit,
  ) async {
    if (!state.canLoadMore) return;
    emit(
      state.copyWith(paginationStatus: RequestStatus.loading, failure: null),
    );
    await _loadPage(
      page: state.currentPage + 1,
      forceRefresh: false,
      emit: emit,
    );
  }

  Future<void> _loadPage({
    required int page,
    required bool forceRefresh,
    required Emitter<CatalogState> emit,
  }) async {
    _cancelToken?.cancel();
    final token = CancelToken();
    _cancelToken = token;

    final result = await _getCatalogItems(
      page: page,
      forceRefresh: forceRefresh,
      cancelToken: token,
    );

    if (emit.isDone || token.isCancelled) return;

    result.fold(
      (failure) {
        if (page == 1) {
          emit(
            state.copyWith(
              status: state.items.isEmpty
                  ? RequestStatus.failure
                  : RequestStatus.success,
              failure: failure,
            ),
          );
        } else {
          emit(
            state.copyWith(
              paginationStatus: RequestStatus.failure,
              failure: failure,
            ),
          );
        }
      },
      (newItems) {
        final merged = page == 1 ? newItems : [...state.items, ...newItems];
        emit(
          state.copyWith(
            status: RequestStatus.success,
            paginationStatus: RequestStatus.success,
            items: merged,
            currentPage: page,
            hasReachedMax: newItems.isEmpty,
            failure: null,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancelToken?.cancel();
    return super.close();
  }
}
```

---

## 10. Page & View (`presentation/pages/<feature>_page.dart` & `<feature>_view.dart`)

### Best Practices
1. **Split Page vs. View**:
   - **`<Feature>Page`** is the GoRouter destination: provides the Bloc (`BlocProvider` for factory / `BlocProvider.value` for singleton) and wires `BlocListener` for one-shot side effects (SnackBars, dialogs, navigation).
   - **`<Feature>View`** is pure presentation with **zero `getIt` calls** — making widget tests trivial by pumping `BlocProvider.value(value: mockBloc, child: const CatalogView())`.
2. **Always `CustomScrollView` + Slivers** — **never** `ListView`, `GridView`, or `shrinkWrap: true`.
3. **Small `const` Widget Classes, Not `_buildX()` Methods**:
   - Extract sliver sections, cards, and footers into private `StatelessWidget` classes (`_CatalogBodySliver`, `_CatalogItemTile`, `_PaginationFooterSliver`) so Flutter preserves `Element` identity, caches `const` subtrees, and limits rebuilds via `BlocSelector` / `BlocBuilder(buildWhen: ...)`.
4. **All 4 UI States Handled**: Loading (`AppSkeletonizerSliver`), Empty (`AppEmptyState`), Error (`AppErrorState` with retry), Success (`AppSliverGrid` / `AppSliverList`).
5. **Design System + RTL + Responsive + Reconnect**:
   - Import `package:material_ui/material_ui.dart` and `package:mousa_store/core/utils/context_extensions.dart`.
   - Use `EdgeInsetsDirectional`, `AppScreenUtils.adaptiveGridColumns`, `AppImage`, and `AutoRefreshOnReconnect` where appropriate.

### Canonical Template — Page (`presentation/pages/catalog_page.dart`)

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/utils/custom_snack_bar.dart';
import 'package:mousa_store/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:mousa_store/features/catalog/presentation/pages/catalog_view.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<CatalogBloc>()..add(const CatalogStarted()),
    child: BlocListener<CatalogBloc, CatalogState>(
      listenWhen: (previous, current) =>
          previous.failure != current.failure &&
          current.failure != null &&
          current.items.isNotEmpty,
      listener: (context, state) {
        CustomSnackBar.show(
          context,
          state.failure!.errorMessage,
          type: CustomSnackBarType.error,
        );
      },
      child: const CatalogView(),
    ),
  );
}
```

### Canonical Template — View (`presentation/pages/catalog_view.dart`)

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_image.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/app_sliver_grid.dart';
import 'package:mousa_store/core/widgets/custom_loading_indicator.dart';
import 'package:mousa_store/features/catalog/domain/entities/product_item.dart';
import 'package:mousa_store/features/catalog/presentation/bloc/catalog_bloc.dart';

class CatalogView extends StatefulWidget {
  const CatalogView({super.key});

  @override
  State<CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<CatalogView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      context.read<CatalogBloc>().add(const CatalogLoadMoreRequested());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<CatalogBloc>()..add(const CatalogRefreshed());
    await bloc.stream.firstWhere((s) => s.status != RequestStatus.loading);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.home_tab)),
    body: RefreshIndicator(
      onRefresh: _onRefresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: const [
          _CatalogBodySliver(),
          _PaginationFooterSliver(),
          SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    ),
  );
}

class _CatalogBodySliver extends StatelessWidget {
  const _CatalogBodySliver();

  static const _placeholderItems = <ProductItem>[
    ProductItem(id: 0, name: 'Placeholder Product', price: 999, imageUrl: ''),
    ProductItem(id: 1, name: 'Placeholder Product', price: 999, imageUrl: ''),
    ProductItem(id: 2, name: 'Placeholder Product', price: 999, imageUrl: ''),
    ProductItem(id: 3, name: 'Placeholder Product', price: 999, imageUrl: ''),
  ];

  @override
  Widget build(BuildContext context) => BlocBuilder<CatalogBloc, CatalogState>(
    buildWhen: (prev, curr) =>
        prev.status != curr.status ||
        prev.items != curr.items ||
        prev.failure != curr.failure,
    builder: (context, state) {
      if (state.isInitialLoading) {
        return const AppSkeletonizerSliver(
          sliver: _CatalogGridSliver(items: _placeholderItems),
        );
      }

      if (state.isInitialFailure) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorState(
            message: state.failure?.errorMessage,
            onRetry: () =>
                context.read<CatalogBloc>().add(const CatalogStarted()),
          ),
        );
      }

      if (state.isEmpty) {
        return SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            title: context.l10n.no_products_found_text,
            actionLabel: context.l10n.try_again_text,
            onActionTap: () =>
                context.read<CatalogBloc>().add(const CatalogRefreshed()),
          ),
        );
      }

      return _CatalogGridSliver(items: state.items);
    },
  );
}

class _CatalogGridSliver extends StatelessWidget {
  const _CatalogGridSliver({required this.items});

  final List<ProductItem> items;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: context.spacing.screenPadding,
      vertical: context.spacing.md,
    ),
    sliver: AppSliverGrid<ProductItem>(
      items: items,
      isLoading: false,
      crossAxisSpacing: context.spacing.cardGap,
      mainAxisSpacing: context.spacing.cardGap,
      itemBuilder: (context, item, index) => _CatalogItemCard(item: item),
    ),
  );
}

class _CatalogItemCard extends StatelessWidget {
  const _CatalogItemCard({required this.item});

  final ProductItem item;

  @override
  Widget build(BuildContext context) {
    final isDark = context.theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: context.radius.cardBorder,
        border: Border.all(color: context.colors.border),
        boxShadow: isDark ? context.shadows.cardDark : context.shadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppImage(
              image: item.imageUrl,
              width: double.infinity,
              borderRadius: context.radius.cardBorder,
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.all(context.spacing.sm),
            child: Text(
              item.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.typography.label,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationFooterSliver extends StatelessWidget {
  const _PaginationFooterSliver();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<CatalogBloc, CatalogState, RequestStatus>(
        selector: (state) => state.paginationStatus,
        builder: (context, paginationStatus) {
          if (paginationStatus != RequestStatus.loading) {
            return const SliverToBoxAdapter(child: SizedBox.shrink());
          }
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: context.spacing.md,
              ),
              child: const Center(child: CustomLoadingIndicator()),
            ),
          );
        },
      );
}
```

---

## 11. Anti-Patterns to Reject in Code Review

| Anti-Pattern | Why It Hurts | Do This Instead |
| :--- | :--- | :--- |
| `typedef FooModel = Foo;` | Couples Domain & Presentation to backend JSON changes | Separate `Entity` (Domain) + `Model` with `toEntity()` (Data) |
| `Widget _buildHeader(BuildContext context)` | Loses `const` caching, breaks Element reuse, forces full-page rebuilds | Extract `const _HeaderSliver extends StatelessWidget` |
| `ListView` / `GridView` / `shrinkWrap: true` | Breaks unified scroll physics & causes O(N) layout/jank | `CustomScrollView` + `AppSliverList` / `AppSliverGrid` / `SliverList.builder` |
| `try/catch` inside Blocs with raw `Exception` | Leaks server/network internals & duplicates mapping | Return `Either<Failure, T>` from Repository; use `result.fold(...)` in Bloc |
| Calling `getIt<...>()` inside `View` widgets | Makes widget testing hard & hides dependencies | Provide Bloc in `*Page`; read via `context.read` / `BlocSelector` in `*View` |
| Union states that drop `items` on loading/error | Causes screen flash & destroys scroll position on refresh | Single `@freezed` state keeping `items` alongside `status` & `failure` |
| `MediaQuery.of(context)` | Rebuilds widget on keyboard/inset/textScale changes | Scoped `MediaQuery.sizeOf(context)` / `paddingOf` / `devicePixelRatioOf` |
