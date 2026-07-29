import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:test_app/features/orders/domain/entities/order.dart';
import 'package:test_app/features/orders/domain/usecases/get_orders.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_event.dart';
import 'package:test_app/features/orders/presentation/bloc/orders_state.dart';

EventTransformer<E> debounce<E>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  OrdersBloc({required this.getOrders}) : super(OrdersInitial()) {
    on<LoadOrders>(_onLoadOrders);
    on<RefreshOrders>(_onRefreshOrders);
    on<LoadNextPage>(_onLoadNextPage);

    // Apply 300ms debounce to search queries to reduce api stress
    on<SearchOrders>(
      _onSearchOrders,
      transformer: debounce(const Duration(milliseconds: 300)),
    );

    on<FilterOrders>(_onFilterOrders);
    on<ClearFilters>(_onClearFilters);
  }
  final GetOrders getOrders;

  int _currentPage = 1;
  static const int _limit = 10;

  Future<void> _onLoadOrders(
    LoadOrders event,
    Emitter<OrdersState> emit,
  ) async {
    emit(OrdersLoading());
    _currentPage = 1;

    final result = await getOrders(const GetOrdersParams());

    result.fold((failure) => emit(OrdersError(failure.message)), (orders) {
      if (orders.isEmpty) {
        emit(const OrdersEmpty());
      } else {
        emit(
          OrdersLoaded(orders: orders, hasReachedMax: orders.length < _limit),
        );
      }
    });
  }

  Future<void> _onRefreshOrders(
    RefreshOrders event,
    Emitter<OrdersState> emit,
  ) async {
    final currentState = state;
    var existingOrders = <Order>[];
    String? search;
    var status = 'All';

    if (currentState is OrdersLoaded) {
      existingOrders = currentState.orders;
      search = currentState.searchQuery;
      status = currentState.statusFilter;
    }

    emit(OrdersRefreshing(existingOrders));
    _currentPage = 1;

    final result = await getOrders(
      GetOrdersParams(search: search, status: status),
    );

    result.fold((failure) => emit(OrdersError(failure.message)), (orders) {
      if (orders.isEmpty) {
        emit(OrdersEmpty(searchQuery: search, statusFilter: status));
      } else {
        emit(
          OrdersLoaded(
            orders: orders,
            hasReachedMax: orders.length < _limit,
            searchQuery: search,
            statusFilter: status,
          ),
        );
      }
    });
  }

  Future<void> _onLoadNextPage(
    LoadNextPage event,
    Emitter<OrdersState> emit,
  ) async {
    final currentState = state;
    if (currentState is! OrdersLoaded || currentState.hasReachedMax) return;

    emit(OrdersLoadingMore(currentState.orders));
    final nextPage = _currentPage + 1;

    final result = await getOrders(
      GetOrdersParams(
        page: nextPage,
        search: currentState.searchQuery,
        status: currentState.statusFilter,
      ),
    );

    result.fold((failure) => emit(OrdersError(failure.message)), (newOrders) {
      if (newOrders.isEmpty) {
        emit(currentState.copyWith(hasReachedMax: true));
      } else {
        _currentPage = nextPage;
        emit(
          currentState.copyWith(
            orders: currentState.orders + newOrders,
            hasReachedMax: newOrders.length < _limit,
          ),
        );
      }
    });
  }

  Future<void> _onSearchOrders(
    SearchOrders event,
    Emitter<OrdersState> emit,
  ) async {
    final currentState = state;
    var status = 'All';

    if (currentState is OrdersLoaded) {
      status = currentState.statusFilter;
    } else if (currentState is OrdersEmpty) {
      status = currentState.statusFilter;
    }

    emit(OrdersLoading());
    _currentPage = 1;

    final result = await getOrders(
      GetOrdersParams(search: event.query, status: status),
    );

    result.fold((failure) => emit(OrdersError(failure.message)), (orders) {
      if (orders.isEmpty) {
        emit(OrdersEmpty(searchQuery: event.query, statusFilter: status));
      } else {
        emit(
          OrdersLoaded(
            orders: orders,
            hasReachedMax: orders.length < _limit,
            searchQuery: event.query,
            statusFilter: status,
          ),
        );
      }
    });
  }

  Future<void> _onFilterOrders(
    FilterOrders event,
    Emitter<OrdersState> emit,
  ) async {
    final currentState = state;
    String? search;

    if (currentState is OrdersLoaded) {
      search = currentState.searchQuery;
    } else if (currentState is OrdersEmpty) {
      search = currentState.searchQuery;
    }

    emit(OrdersLoading());
    _currentPage = 1;

    final result = await getOrders(
      GetOrdersParams(search: search, status: event.status),
    );

    result.fold((failure) => emit(OrdersError(failure.message)), (orders) {
      if (orders.isEmpty) {
        emit(OrdersEmpty(searchQuery: search, statusFilter: event.status));
      } else {
        emit(
          OrdersLoaded(
            orders: orders,
            hasReachedMax: orders.length < _limit,
            searchQuery: search,
            statusFilter: event.status,
          ),
        );
      }
    });
  }

  Future<void> _onClearFilters(
    ClearFilters event,
    Emitter<OrdersState> emit,
  ) async {
    emit(OrdersLoading());
    _currentPage = 1;

    final result = await getOrders(const GetOrdersParams());

    result.fold((failure) => emit(OrdersError(failure.message)), (orders) {
      if (orders.isEmpty) {
        emit(const OrdersEmpty());
      } else {
        emit(
          OrdersLoaded(orders: orders, hasReachedMax: orders.length < _limit),
        );
      }
    });
  }
}
