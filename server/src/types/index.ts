export type OrderStatus =
  | 'Pending'
  | 'Confirmed'
  | 'Packed'
  | 'OutForDelivery'
  | 'Delivered'
  | 'Cancelled';

export interface ProductItem {
  name: string;
  quantity: number;
  price: number;
}

export interface Order {
  id: string;
  orderNumber: string;
  customerName: string;
  phone: string;
  address: string;
  city: string;
  state: string;
  postalCode: string;
  products: ProductItem[];
  quantity: number;
  totalAmount: number;
  assignedEmployee: string; // Employee Name
  status: OrderStatus;
  createdAt: string; // ISO String
  updatedAt: string; // ISO String
  version: number;
}

export interface Employee {
  id: string;
  name: string;
  role: string;
  department: string;
  createdAt: string;
}

export interface ApiResponse<T> {
  success: boolean;
  message: string;
  data: T;
  meta?: PaginationMeta;
}

export interface PaginationMeta {
  total: number;
  currentPage: number;
  pageSize: number;
  totalPages: number;
}
