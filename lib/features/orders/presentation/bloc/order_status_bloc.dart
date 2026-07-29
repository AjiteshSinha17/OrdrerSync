import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/features/orders/domain/usecases/update_order_status.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_event.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_state.dart';

class OrderStatusBloc extends Bloc<OrderStatusEvent, OrderStatusState> {
  OrderStatusBloc({required this.updateOrderStatus})
    : super(OrderStatusInitial()) {
    on<UpdateStatus>(_onUpdateStatus);
    on<Reset>(_onReset);
  }
  final UpdateOrderStatus updateOrderStatus;

  Future<void> _onUpdateStatus(
    UpdateStatus event,
    Emitter<OrderStatusState> emit,
  ) async {
    emit(OrderStatusSubmitting());
    final result = await updateOrderStatus(event.orderId, event.status);

    result.fold(
      (failure) => emit(OrderStatusError(failure.message)),
      (order) => emit(OrderStatusSuccess(order)),
    );
  }

  void _onReset(Reset event, Emitter<OrderStatusState> emit) {
    emit(OrderStatusInitial());
  }
}
