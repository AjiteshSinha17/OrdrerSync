import { z } from 'zod';

export const loginSchema = z.object({
  name: z.string({
    required_error: 'Employee name is required',
  }).min(1, 'Employee name cannot be empty'),
});
