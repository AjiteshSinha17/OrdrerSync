import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/features/orders/domain/usecases/get_order_details.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_event.dart';
import 'package:test_app/features/orders/presentation/bloc/order_details_state.dart';

class OrderDetailsBloc extends Bloc<OrderDetailsEvent, OrderDetailsState> {
  OrderDetailsBloc({required this.getOrderDetails})
    : super(OrderDetailsInitial()) {
    on<LoadDetails>(_onLoadDetails);
    on<RefreshDetails>(_onRefreshDetails);
  }
  final GetOrderDetails getOrderDetails;

  Future<void> _onLoadDetails(
    LoadDetails event,
    Emitter<OrderDetailsState> emit,
  ) async {
    emit(OrderDetailsLoading());
    final result = await getOrderDetails(event.orderId);

    result.fold(
      (failure) => emit(OrderDetailsError(failure.message)),
      (order) => emit(OrderDetailsLoaded(order)),
    );
  }

  Future<void> _onRefreshDetails(
    RefreshDetails event,
    Emitter<OrderDetailsState> emit,
  ) async {
    final currentState = state;
    if (currentState is OrderDetailsLoaded) {
      emit(OrderDetailsRefreshing(currentState.order));
    } else {
      emit(OrderDetailsLoading());
    }

    final result = await getOrderDetails(event.orderId);

    result.fold(
      (failure) => emit(OrderDetailsError(failure.message)),
      (order) => emit(OrderDetailsLoaded(order)),
    );
  }
}
