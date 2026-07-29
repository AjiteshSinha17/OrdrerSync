import { Request, Response, NextFunction } from 'express';
import { OrderService } from '../services/order_service';
import { orderQuerySchema, orderUpdateSchema } from '../validators/order_validator';

export class OrderController {
  private orderService: OrderService;

  constructor() {
    this.orderService = new OrderService();
  }

  getOrders = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const result = orderQuerySchema.safeParse(req.query);
      if (!result.success) {
        res.status(400).json({
          success: false,
          message: 'Invalid query parameters',
          data: result.error.format()
        });
        return;
      }

      const { page = 1, limit = 10, ...filters } = result.data;
      const paginatedResult = await this.orderService.getOrders({
        page,
        limit,
        ...filters
      });

      const totalPages = Math.ceil(paginatedResult.total / limit);

      res.status(200).json({
        success: true,
        message: 'Orders retrieved successfully',
        data: paginatedResult.items,
        meta: {
          total: paginatedResult.total,
          currentPage: page,
          pageSize: limit,
          totalPages
        }
      });
    } catch (e) {
      next(e);
    }
  };

  getOrderById = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const order = await this.orderService.getOrderById(req.params.id);
      if (!order) {
        res.status(404).json({
          success: false,
          message: 'Order not found',
          data: null
        });
        return;
      }

      res.status(200).json({
        success: true,
        message: 'Order retrieved successfully',
        data: order
      });
    } catch (e) {
      next(e);
    }
  };

  updateOrderStatus = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const bodyResult = orderUpdateSchema.safeParse(req.body);
      if (!bodyResult.success) {
        res.status(400).json({
          success: false,
          message: 'Validation failed',
          data: bodyResult.error.format()
        });
        return;
      }

      const updatedOrder = await this.orderService.updateOrderStatus(
        req.params.id,
        bodyResult.data.status
      );

      res.status(200).json({
        success: true,
        message: 'Order status updated successfully',
        data: {
          id: updatedOrder.id,
          status: updatedOrder.status,
          updatedAt: updatedOrder.updatedAt,
          version: updatedOrder.version
        }
      });
    } catch (e: any) {
      // Catch business logic errors (e.g. invalid status transitions)
      res.status(400).json({
        success: false,
        message: e.message || 'Failed to update order status',
        data: null
      });
    }
  };
}
