import { Router } from 'express';
import { AuthController } from '../controllers/auth_controller';
import { OrderController } from '../controllers/order_controller';

const router = Router();
const authController = new AuthController();
const orderController = new OrderController();

// Auth Endpoints
router.post('/login', authController.login);
router.get('/employees', authController.getEmployees);

// Orders Endpoints
router.get('/orders', orderController.getOrders);
router.get('/orders/:id', orderController.getOrderById);
router.patch('/orders/:id', orderController.updateOrderStatus);

export default router;
