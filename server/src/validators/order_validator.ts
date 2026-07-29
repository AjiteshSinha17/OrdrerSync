import { z } from 'zod';

export const orderQuerySchema = z.object({
  page: z.preprocess((val) => parseInt(val as string, 10), z.number().int().min(1)).optional(),
  limit: z.preprocess((val) => parseInt(val as string, 10), z.number().int().min(1)).optional(),
  status: z.enum(['Pending', 'Confirmed', 'Packed', 'OutForDelivery', 'Delivered', 'Cancelled']).optional(),
  search: z.string().optional(),
  employee: z.string().optional(),
  sortBy: z.string().optional(),
  sortOrder: z.enum(['asc', 'desc']).optional(),
});

export const orderUpdateSchema = z.object({
  status: z.enum(['Pending', 'Confirmed', 'Packed', 'OutForDelivery', 'Delivered', 'Cancelled'], {
    required_error: 'Status is required',
    invalid_type_error: 'Invalid order status',
  }),
});
