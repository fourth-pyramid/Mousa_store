import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/enums/request_status.dart';
import 'package:mousa_store/core/utils/keyed_debouncer.dart';
import 'package:mousa_store/features/cart/data/models/cart_response.dart';
import 'package:mousa_store/features/cart/domain/usecases/cart_use_cases.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_event.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_state.dart';

export 'cart_event.dart';
export 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required this.getCartUseCase,
    required this.addToCartUseCase,
    required this.updateCartItemUseCase,
    required this.removeFromCartUseCase,
    this.clearGuestCartUseCase,
  }) : super(const CartState()) {
    on<CartFetchRequested>(_onFetchRequested);
    on<CartItemAdded>(_onItemAdded);
    on<CartQuantityUpdated>(_onQuantityUpdated);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartGuestCleared>(_onGuestCleared);
    on<CartResetRequested>(_onResetRequested);
  }

  final GetCartUseCase getCartUseCase;
  final AddToCartUseCase addToCartUseCase;
  final UpdateCartItemUseCase updateCartItemUseCase;
  final RemoveFromCartUseCase removeFromCartUseCase;
  final ClearGuestCartUseCase? clearGuestCartUseCase;

  final _debouncer = KeyedDebouncer<int>();
  final Map<int, int> _pendingQuantities = {};
  final Map<int, int> _quantityVersions = {};
  Future<void> _quantityWrites = Future.value();
  CancelToken? _fetchCancelToken;
  int _generation = 0;
  DateTime? _lastFetchedAt;

  /// True when the cart was freshly fetched from the server within [window]
  /// and no local quantity writes are still pending.
  bool hasFreshCart([Duration window = const Duration(seconds: 15)]) =>
      state.status == RequestStatus.success &&
      _pendingQuantities.isEmpty &&
      _lastFetchedAt != null &&
      DateTime.now().difference(_lastFetchedAt!) < window;

  Cart _withPending(Cart cart) {
    if (_pendingQuantities.isEmpty) return cart;
    final items = cart.items.map((item) {
      final quantity = _pendingQuantities[item.propertyId ?? item.id];
      if (quantity == null) return item;
      final basePrice = double.tryParse(item.price) ?? 0.0;
      final discount = item.offers?.isNotEmpty ?? false
          ? item.offers!.first.discountPrice
          : 0.0;
      return item.copyWith(
        quantity: quantity,
        lineTotal: basePrice * (1 - discount / 100) * quantity,
      );
    }).toList();
    return cart.copyWith(
      items: items,
      total: items.fold<double>(
        0,
        (sum, item) =>
            sum +
            (item.lineTotal ??
                (double.tryParse(item.price) ?? 0) * item.quantity),
      ),
    );
  }

  Future<void> getCart({bool silent = false, int? governorateId}) async {
    add(CartFetchRequested(silent: silent, governorateId: governorateId));
  }

  Future<void> addToCart({
    required int propertyId,
    required int quantity,
    CartItem? guestItem,
  }) async {
    add(
      CartItemAdded(
        propertyId: propertyId,
        quantity: quantity,
        guestItem: guestItem,
      ),
    );
  }

  Future<void> clearGuestCart() async {
    add(const CartGuestCleared());
  }

  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    add(CartQuantityUpdated(cartItemId: cartItemId, quantity: quantity));
  }

  Future<void> removeItem({required int cartItemId}) async {
    add(CartItemRemoved(cartItemId: cartItemId));
  }

  void reset() {
    add(const CartResetRequested());
  }

  Future<void> _onFetchRequested(
    CartFetchRequested event,
    Emitter<CartState> emit,
  ) async {
    final generation = _generation;
    _fetchCancelToken?.cancel('Cancelled by a newer cart fetch');
    final cancelToken = CancelToken();
    _fetchCancelToken = cancelToken;

    if (!event.silent) {
      emit(state.copyWith(status: RequestStatus.loading));
    }

    final result = await getCartUseCase(
      governorateId: event.governorateId,
      cancelToken: cancelToken,
    );
    if (emit.isDone || cancelToken.isCancelled || generation != _generation) {
      return;
    }

    result.fold(
      (failure) {
        if (!event.silent) {
          emit(
            state.copyWith(
              status: RequestStatus.failure,
              errorMessage: failure.errorMessage,
            ),
          );
        }
      },
      (response) {
        _lastFetchedAt = DateTime.now();
        final newCart = response.cart == null
            ? null
            : _withPending(response.cart!);

        if (newCart == null) {
          emit(
            CartState(
              status: RequestStatus.success,
              actionStatus: state.actionStatus,
              successType: state.successType,
            ),
          );
        } else {
          emit(state.copyWith(status: RequestStatus.success, cart: newCart));
        }
      },
    );
  }

  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    final generation = _generation;
    emit(state.copyWith(actionStatus: RequestStatus.loading));

    final addResult = await addToCartUseCase(
      propertyId: event.propertyId,
      quantity: event.quantity,
      guestItem: event.guestItem,
    );
    if (emit.isDone || generation != _generation) return;

    await addResult.fold(
      (failure) async {
        emit(
          state.copyWith(
            actionStatus: RequestStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        );
      },
      (_) async {
        var updatedCart = state.cart;
        final fetchResult = await getCartUseCase();
        if (!emit.isDone && generation == _generation) {
          fetchResult.fold((_) {}, (response) {
            _lastFetchedAt = DateTime.now();
            updatedCart = response.cart == null
                ? null
                : _withPending(response.cart!);
          });
        }
        if (emit.isDone || generation != _generation) return;

        emit(
          state.copyWith(
            status: RequestStatus.success,
            cart: updatedCart,
            actionStatus: RequestStatus.success,
            successType: CartSuccessType.added,
          ),
        );
      },
    );
  }

  Future<void> _onQuantityUpdated(
    CartQuantityUpdated event,
    Emitter<CartState> emit,
  ) async {
    final id = event.cartItemId;
    final generation = _generation;
    final version = (_quantityVersions[id] ?? 0) + 1;
    _quantityVersions[id] = version;
    _pendingQuantities[id] = event.quantity;
    if (state.cart != null) {
      emit(state.copyWith(cart: _withPending(state.cart!)));
    }

    if (!await _debouncer.wait(id, const Duration(milliseconds: 500))) return;
    if (emit.isDone || generation != _generation) return;
    final previousWrite = _quantityWrites;
    final completed = Completer<void>();
    _quantityWrites = completed.future;
    try {
      await previousWrite;
      if (emit.isDone ||
          generation != _generation ||
          _quantityVersions[id] != version) {
        return;
      }
      final updateResult = await updateCartItemUseCase(
        cartItemId: id,
        quantity: event.quantity,
      );
      if (emit.isDone || generation != _generation) return;

      await updateResult.fold(
        (failure) async {
          await _recoverCartAfterUpdateFailure(
            id: id,
            version: version,
            generation: generation,
            errorMessage: failure.errorMessage,
            emit: emit,
          );
        },
        (response) async {
          if (!response.success) {
            await _recoverCartAfterUpdateFailure(
              id: id,
              version: version,
              generation: generation,
              errorMessage: response.message ?? 'Cart update failed',
              emit: emit,
            );
            return;
          }
          var cart = response.cart;
          if (cart == null) {
            final fallback = await getCartUseCase();
            if (emit.isDone || generation != _generation) return;
            cart = fallback.fold((_) => null, (r) => r.cart);
          }
          if (_quantityVersions[id] == version) _pendingQuantities.remove(id);
          if (cart != null) {
            emit(
              state.copyWith(
                cart: _withPending(cart),
                actionStatus: RequestStatus.success,
                successType: CartSuccessType.updated,
              ),
            );
          }
        },
      );
    } finally {
      completed.complete();
    }
  }

  Future<void> _recoverCartAfterUpdateFailure({
    required int id,
    required int version,
    required int generation,
    required String errorMessage,
    required Emitter<CartState> emit,
  }) async {
    if (emit.isDone || generation != _generation) return;
    if (_quantityVersions[id] == version) _pendingQuantities.remove(id);
    final fetched = await getCartUseCase();
    if (emit.isDone || generation != _generation) return;
    fetched.fold((_) {}, (r) {
      if (r.cart != null) emit(state.copyWith(cart: _withPending(r.cart!)));
    });
    if (!emit.isDone && generation == _generation) {
      emit(
        state.copyWith(
          actionStatus: RequestStatus.failure,
          errorMessage: errorMessage,
        ),
      );
    }
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    _debouncer.cancel(event.cartItemId);
    _pendingQuantities.remove(event.cartItemId);
    _quantityVersions[event.cartItemId] =
        (_quantityVersions[event.cartItemId] ?? 0) + 1;
    await _quantityWrites;
    if (emit.isDone) return;
    final previousCart = state.cart;
    emit(state.copyWith(actionStatus: RequestStatus.loading));

    if (previousCart != null) {
      var newTotal = 0.0;
      final updatedItems = previousCart.items
          .where((item) => (item.propertyId ?? item.id) != event.cartItemId)
          .map((item) {
            if (item.lineTotal != null) {
              newTotal += item.lineTotal!;
            } else {
              final basePrice = double.tryParse(item.price) ?? 0.0;
              var unitPrice = basePrice;
              if (item.offers != null && item.offers!.isNotEmpty) {
                final discountPercentage = item.offers!.first.discountPrice;
                unitPrice = basePrice * (1 - (discountPercentage / 100));
              }
              newTotal += unitPrice * item.quantity;
            }
            return item;
          })
          .toList();

      emit(
        state.copyWith(
          cart: previousCart.copyWith(items: updatedItems, total: newTotal),
        ),
      );
    }

    final result = await removeFromCartUseCase(cartItemId: event.cartItemId);
    if (emit.isDone) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          cart: previousCart,
          actionStatus: RequestStatus.failure,
          errorMessage: failure.errorMessage,
        ),
      ),
      (_) {
        emit(
          state.copyWith(
            actionStatus: RequestStatus.success,
            successType: CartSuccessType.removed,
          ),
        );
        add(const CartFetchRequested(silent: true));
      },
    );
  }

  Future<void> _onGuestCleared(
    CartGuestCleared event,
    Emitter<CartState> emit,
  ) async {
    _generation++;
    _fetchCancelToken?.cancel('Guest cart cleared');
    _lastFetchedAt = null;
    _pendingQuantities.clear();
    _quantityVersions.clear();
    _debouncer.cancelAll();
    if (clearGuestCartUseCase != null) {
      await clearGuestCartUseCase!();
    }
    emit(const CartState(status: RequestStatus.success));
  }

  void _onResetRequested(CartResetRequested event, Emitter<CartState> emit) {
    _generation++;
    _fetchCancelToken?.cancel('Cart reset');
    _lastFetchedAt = null;
    _pendingQuantities.clear();
    _quantityVersions.clear();
    _debouncer.cancelAll();
    emit(const CartState());
  }

  @override
  Future<void> close() {
    _generation++;
    _fetchCancelToken?.cancel('CartBloc closed');
    _debouncer.cancelAll();
    return super.close();
  }
}
