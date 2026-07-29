import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/utils/string_utils.dart';
import 'package:test_app/core/widgets/app_text_field.dart';
import 'package:test_app/core/widgets/loading_indicator.dart';
import 'package:test_app/core/widgets/neumorphic_card.dart';
import 'package:test_app/core/widgets/primary_button.dart';
import 'package:test_app/core/widgets/success_dialog.dart';
import 'package:test_app/features/orders/data/models/order_model.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_bloc.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_event.dart';
import 'package:test_app/features/orders/presentation/bloc/order_status_state.dart';

class UpdateStatusPage extends StatefulWidget {
  const UpdateStatusPage({required this.orderId, super.key});
  final String orderId;

  @override
  State<UpdateStatusPage> createState() => _UpdateStatusPageState();
}

class _UpdateStatusPageState extends State<UpdateStatusPage> {
  late OrderStatusBloc _statusBloc;
  final _commentController = TextEditingController();

  OrderModel? _order;
  String? _selectedStatus;
  List<String> _allowedStatuses = [];

  @override
  void initState() {
    super.initState();
    _statusBloc = sl<OrderStatusBloc>()..add(Reset());
    _loadOrderDetails();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _loadOrderDetails() {
    try {
      final box = Hive.box<dynamic>(StorageConstants.boxOrders);
      final order = box.get(widget.orderId);
      if (order is OrderModel) {
        setState(() {
          _order = order;
          _allowedStatuses = _getAllowedTransitions(order.status);
          if (_allowedStatuses.isNotEmpty) {
            _selectedStatus = _allowedStatuses.first;
          }
        });
      }
    } catch (_) {}
  }

  List<String> _getAllowedTransitions(String current) {
    switch (current.toLowerCase()) {
      case 'pending':
        return ['Confirmed', 'Cancelled'];
      case 'confirmed':
        return ['Packed', 'Cancelled'];
      case 'packed':
        return ['OutForDelivery', 'Cancelled'];
      case 'outfordelivery':
        return ['Delivered', 'Cancelled'];
      default:
        return [];
    }
  }

  void _onSubmit() {
    if (_selectedStatus == null) return;
    HapticFeedback.mediumImpact();
    _statusBloc.add(
      UpdateStatus(orderId: widget.orderId, status: _selectedStatus!),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Update Order Status')),
        body: const Center(child: Text('Order details could not be found.')),
      );
    }

    return BlocProvider.value(
      value: _statusBloc,
      child: Scaffold(
        backgroundColor: context.colorScheme.surface,
        appBar: AppBar(
          title: Text(
            'Update ${_order!.orderNumber}',
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.bold,
            ),
          ),
          elevation: 0,
        ),
        body: BlocConsumer<OrderStatusBloc, OrderStatusState>(
          listener: (context, state) {
            if (state is OrderStatusSuccess) {
              SuccessDialog.show(
                context,
                title: 'Status Updated',
                message:
                    'Order status changed to "${StringUtils.formatStatus(_selectedStatus ?? '')}".\nPending sync has been registered.',
                actionLabel: 'Back to Orders',
                onAction: () => context.pop(),
              );
            } else if (state is OrderStatusError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                ),
              );
            }
          },
          builder: (context, state) {
            final isSubmitting = state is OrderStatusSubmitting;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current Status Indicator Card
                  NeumorphicCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Current Status:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[600],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            StringUtils.formatStatus(_order!.status),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Allowed status dropdown selector
                  Text(
                    'SELECT NEW STATUS',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  NeumorphicCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedStatus,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: Colors.grey,
                        ),
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        items: _allowedStatuses
                            .map(
                              (s) => DropdownMenuItem<String>(
                                value: s,
                                child: Text(
                                  s == 'OutForDelivery'
                                      ? 'Out For Delivery'
                                      : s,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedStatus = val;
                                  });
                                }
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Comment field
                  Text(
                    'ADDITIONAL COMMENTS',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _commentController,
                    hintText: 'Describe status details, delivery notes...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),

                  // Photo placeholder
                  Text(
                    'ATTACH PROOF (OPTIONAL)',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: isSubmitting
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Mock Camera launched - file placeholder registered.',
                                ),
                              ),
                            );
                          },
                    child: SizedBox(
                      height: 120,
                      child: NeumorphicCard(
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt,
                                size: 32,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to Take Photo',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Signature placeholder
                  Text(
                    'CUSTOMER SIGNATURE (OPTIONAL)',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: isSubmitting
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Mock Signature pad launched - signature registered.',
                                ),
                              ),
                            );
                          },
                    child: SizedBox(
                      height: 100,
                      child: NeumorphicCard(
                        padding: EdgeInsets.zero,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.gesture,
                                size: 28,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to Sign',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  if (isSubmitting)
                    const Center(child: LoadingIndicator())
                  else
                    PrimaryButton(
                      text: 'Submit Update',
                      onPressed: _selectedStatus != null ? _onSubmit : null,
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
