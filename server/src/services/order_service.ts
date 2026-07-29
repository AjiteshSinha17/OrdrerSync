import { OrderRepository, OrderQueryOptions, PaginatedResult } from '../repositories/order_repository';
import { Order, OrderStatus } from '../types';

export class OrderService {
  private orderRepo: OrderRepository;

  constructor() {
    this.orderRepo = new OrderRepository();
  }

  async getOrders(options: OrderQueryOptions): Promise<PaginatedResult<Order>> {
    return this.orderRepo.query(options);
  }

  async getOrderById(id: string): Promise<Order | null> {
    return this.orderRepo.findById(id);
  }

  async updateOrderStatus(id: string, newStatus: OrderStatus): Promise<Order> {
    const order = await this.orderRepo.findById(id);
    if (!order) {
      throw new Error('Order not found');
    }

    // Validate status transition
    const isValid = this.isValidTransition(order.status, newStatus);
    if (!isValid) {
      throw new Error(`Invalid status transition from ${order.status} to ${newStatus}`);
    }

    // Business Logic: increment version, update timestamps
    const updatedOrder: Order = {
      ...order,
      status: newStatus,
      updatedAt: new Date().toISOString(),
      version: order.version + 1
    };

    await this.orderRepo.update(updatedOrder);
    return updatedOrder;
  }

  /// Rules for allowed status transitions
  private isValidTransition(current: OrderStatus, next: OrderStatus): boolean {
    if (current === next) return true;

    // Final states cannot change
    if (current === 'Delivered' || current === 'Cancelled') {
      return false;
    }

    switch (current) {
      case 'Pending':
        return next === 'Confirmed' || next === 'Cancelled';
      case 'Confirmed':
        return next === 'Packed' || next === 'Cancelled';
      case 'Packed':
        return next === 'OutForDelivery' || next === 'Cancelled';
      case 'OutForDelivery':
        return next === 'Delivered' || next === 'Cancelled';
    }

    return false;
  }
}
