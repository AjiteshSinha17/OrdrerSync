import { EmployeeRepository } from '../repositories/employee_repository';
import { Employee } from '../types';

export class AuthService {
  private employeeRepo: EmployeeRepository;

  constructor() {
    this.employeeRepo = new EmployeeRepository();
  }

  async login(name: string): Promise<Employee | null> {
    return this.employeeRepo.findByName(name);
  }

  async getEmployees(): Promise<Employee[]> {
    return this.employeeRepo.getAll();
  }
}
