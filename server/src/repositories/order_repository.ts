import fs from 'fs/promises';
import path from 'path';
import { Order, OrderStatus } from '../types';

export interface OrderQueryOptions {
  page?: number;
  limit?: number;
  status?: OrderStatus;
  search?: string;
  employee?: string;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

export interface PaginatedResult<T> {
  items: T[];
  total: number;
}

export class OrderRepository {
  private readonly dbPath: string;

  constructor() {
    this.dbPath = path.join(__dirname, '../database/orders.json');
  }

  async getAllRaw(): Promise<Order[]> {
    try {
      const data = await fs.readFile(this.dbPath, 'utf8');
      return JSON.parse(data) as Order[];
    } catch {
      return [];
    }
  }

  async saveAll(orders: Order[]): Promise<void> {
    await fs.writeFile(this.dbPath, JSON.stringify(orders, null, 2), 'utf8');
  }

  async findById(id: string): Promise<Order | null> {
    const orders = await this.getAllRaw();
    const order = orders.find(o => o.id === id);
    return order || null;
  }

  async query(options: OrderQueryOptions): Promise<PaginatedResult<Order>> {
    let orders = await this.getAllRaw();

    // 1. Search filter (checks customerName, orderNumber, city, postalCode)
    if (options.search) {
      const searchLower = options.search.toLowerCase();
      orders = orders.filter(
        o =>
          o.customerName.toLowerCase().includes(searchLower) ||
          o.orderNumber.toLowerCase().includes(searchLower) ||
          o.city.toLowerCase().includes(searchLower) ||
          o.postalCode.includes(searchLower)
      );
    }

    // 2. Status filter
    if (options.status) {
      orders = orders.filter(o => o.status === options.status);
    }

    // 3. Employee assignment filter
    if (options.employee) {
      const empLower = options.employee.toLowerCase();
      orders = orders.filter(o => o.assignedEmployee.toLowerCase() === empLower);
    }

    // 4. Sorting
    const sortBy = options.sortBy || 'createdAt';
    const sortOrder = options.sortOrder || 'desc';

    orders.sort((a, b) => {
      let valA = (a as any)[sortBy];
      let valB = (b as any)[sortBy];

      // Safe date comparison
      if (sortBy === 'createdAt' || sortBy === 'updatedAt') {
        valA = new Date(valA).getTime();
        valB = new Date(valB).getTime();
      }

      if (valA < valB) return sortOrder === 'asc' ? -1 : 1;
      if (valA > valB) return sortOrder === 'asc' ? 1 : -1;
      return 0;
    });

    const total = orders.length;

    // 5. Pagination
    const page = options.page || 1;
    const limit = options.limit || 10;
    const startIndex = (page - 1) * limit;
    const items = orders.slice(startIndex, startIndex + limit);

    return {
      items,
      total
    };
  }

  async update(updatedOrder: Order): Promise<void> {
    const orders = await this.getAllRaw();
    const index = orders.findIndex(o => o.id === updatedOrder.id);
    if (index !== -1) {
      orders[index] = updatedOrder;
      await this.saveAll(orders);
    }
  }
}
