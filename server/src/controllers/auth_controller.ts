import { Request, Response, NextFunction } from 'express';
import { AuthService } from '../services/auth_service';
import { loginSchema } from '../validators/auth_validator';

export class AuthController {
  private authService: AuthService;

  constructor() {
    this.authService = new AuthService();
  }

  login = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const result = loginSchema.safeParse(req.body);
      if (!result.success) {
        res.status(400).json({
          success: false,
          message: 'Validation failed',
          data: result.error.format()
        });
        return;
      }

      const employee = await this.authService.login(result.data.name);
      if (!employee) {
        res.status(404).json({
          success: false,
          message: `Employee "${result.data.name}" not found`,
          data: null
        });
        return;
      }

      res.status(200).json({
        success: true,
        message: 'Login successful',
        data: employee
      });
    } catch (e) {
      next(e);
    }
  };

  getEmployees = async (req: Request, res: Response, next: NextFunction): Promise<void> => {
    try {
      const employees = await this.authService.getEmployees();
      res.status(200).json({
        success: true,
        message: 'Employees retrieved successfully',
        data: employees
      });
    } catch (e) {
      next(e);
    }
  };
}
