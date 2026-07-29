import fs from 'fs/promises';
import path from 'path';
import { Employee } from '../types';

export class EmployeeRepository {
  private readonly dbPath: string;

  constructor() {
    this.dbPath = path.join(__dirname, '../database/employees.json');
  }

  async getAll(): Promise<Employee[]> {
    try {
      const data = await fs.readFile(this.dbPath, 'utf8');
      return JSON.parse(data) as Employee[];
    } catch {
      return [];
    }
  }

  async findByName(name: string): Promise<Employee | null> {
    const employees = await this.getAll();
    const employee = employees.find(e => e.name.toLowerCase() === name.toLowerCase());
    return employee || null;
  }
}
