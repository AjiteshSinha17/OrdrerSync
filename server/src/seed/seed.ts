import fs from 'fs';
import path from 'path';
import { v4 as uuidv4 } from 'uuid';
import { Order, Employee, OrderStatus, ProductItem } from '../types';

const DB_DIR = path.join(__dirname, '../database');
const EMPLOYEES_PATH = path.join(DB_DIR, 'employees.json');
const ORDERS_PATH = path.join(DB_DIR, 'orders.json');

const employeesList: string[] = ['Ajitesh', 'Rahul', 'Aman', 'Neha', 'Priya'];

const customerNames = [
  'Rohan Sharma', 'Priya Varma', 'Amit Patel', 'Julianne Moore', 'Vikram Singh',
  'Sunita Rao', 'Karan Johar', 'Meera Kapoor', 'Aditya Roy', 'Ananya Pandey',
  'Suresh Raina', 'Deepika Padukone', 'Ranveer Singh', 'Alia Bhatt', 'Varun Dhawan',
  'Siddharth Malhotra', 'Kiara Advani', 'Rajkummar Rao', 'Ayushmann Khurrana', 'Kriti Sanon'
];

const phoneNumbers = [
  '+919876543210', '+919988776655', '+919123456789', '+919876123456', '+919955443322',
  '+919012345678', '+919321654987', '+919456123789', '+919786453120', '+919234567890'
];

const addresses = [
  { address: 'A-42, Sky Tower, Sector 62', city: 'Noida', state: 'Uttar Pradesh', postalCode: '201301' },
  { address: 'Flat 202, Green Avenue', city: 'Gurgaon', state: 'Haryana', postalCode: '122001' },
  { address: '12/B, MG Road', city: 'South Delhi', state: 'Delhi', postalCode: '110001' },
  { address: '4521 Sunset Blvd', city: 'Los Angeles', state: 'California', postalCode: '90027' },
  { address: 'Building 4B, Kormangala 5th Block', city: 'Bangalore', state: 'Karnataka', postalCode: '560095' },
  { address: 'Flat 103, Hiranandani Gardens', city: 'Powai, Mumbai', state: 'Maharashtra', postalCode: '400076' },
  { address: '22, Salt Lake Sector 5', city: 'Kolkata', state: 'West Bengal', postalCode: '700091' },
  { address: '55, Banjara Hills Road No 3', city: 'Hyderabad', state: 'Telangana', postalCode: '500034' }
];

const catalog: ProductItem[] = [
  { name: 'Keychron K2 V2 Mechanical Keyboard', quantity: 1, price: 9500 },
  { name: 'MX Master 3S Wireless Mouse', quantity: 1, price: 8900 },
  { name: 'AirPods Pro 2nd Gen', quantity: 1, price: 24900 },
  { name: 'Sony WH-1000XM5 Headphones', quantity: 1, price: 29900 },
  { name: 'Kindle Paperwhite 16GB', quantity: 1, price: 14900 },
  { name: 'Dell UltraSharp 27" 4K Monitor', quantity: 1, price: 38900 },
  { name: 'iPad Pro 11-inch M2', quantity: 1, price: 81900 },
  { name: 'Logitech C920 HD Pro Webcam', quantity: 1, price: 7900 }
];

const statuses: OrderStatus[] = [
  'Pending',
  'Confirmed',
  'Packed',
  'OutForDelivery',
  'Delivered',
  'Cancelled'
];

function getRandomElement<T>(arr: T[]): T {
  return arr[Math.floor(Math.random() * arr.length)];
}

function generateMockData() {
  console.log('Seeding mock backend data...');

  // Ensure DB dir exists
  if (!fs.existsSync(DB_DIR)) {
    fs.mkdirSync(DB_DIR, { recursive: true });
  }

  // 1. Seed Employees
  const employees: Employee[] = employeesList.map((name, index) => ({
    id: `EMP-${(index + 1).toString().padStart(4, '0')}`,
    name,
    role: name === 'Ajitesh' ? 'Senior Logistics Lead' : 'Logistics Associate',
    department: 'Warehouse Operations',
    createdAt: new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString() // 30 days ago
  }));
  fs.writeFileSync(EMPLOYEES_PATH, JSON.stringify(employees, null, 2));
  console.log(`Successfully seeded ${employees.length} employees.`);

  // 2. Seed Orders (150 orders)
  const orders: Order[] = [];
  for (let i = 1; i <= 150; i++) {
    const orderNumSuffix = Math.floor(10000 + Math.random() * 90000);
    const orderNumber = `ORD-${orderNumSuffix}-XP`;
    
    // Choose 1 to 3 random products from catalog
    const numProducts = Math.floor(1 + Math.random() * 3);
    const orderProducts: ProductItem[] = [];
    let totalQty = 0;
    let totalAmt = 0;

    for (let p = 0; p < numProducts; p++) {
      const prodTemplate = getRandomElement(catalog);
      // Avoid duplicate product in same order
      if (orderProducts.some(op => op.name === prodTemplate.name)) continue;
      
      const qty = Math.floor(1 + Math.random() * 2);
      orderProducts.push({
        name: prodTemplate.name,
        quantity: qty,
        price: prodTemplate.price
      });
      totalQty += qty;
      totalAmt += prodTemplate.price * qty;
    }

    const addrInfo = getRandomElement(addresses);
    const employeeAssigned = getRandomElement(employeesList);
    const status = getRandomElement(statuses);
    
    // Create random timestamps between 1 to 10 days ago
    const daysAgo = Math.floor(Math.random() * 10);
    const hoursAgo = Math.floor(Math.random() * 24);
    const date = new Date(Date.now() - (daysAgo * 24 + hoursAgo) * 60 * 60 * 1000);

    orders.push({
      id: uuidv4(),
      orderNumber,
      customerName: getRandomElement(customerNames),
      phone: getRandomElement(phoneNumbers),
      address: addrInfo.address,
      city: addrInfo.city,
      state: addrInfo.state,
      postalCode: addrInfo.postalCode,
      products: orderProducts,
      quantity: totalQty,
      totalAmount: totalAmt,
      assignedEmployee: employeeAssigned,
      status,
      createdAt: date.toISOString(),
      updatedAt: date.toISOString(),
      version: 1
    });
  }

  // Sort orders by date descending
  orders.sort((a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime());

  fs.writeFileSync(ORDERS_PATH, JSON.stringify(orders, null, 2));
  console.log(`Successfully seeded ${orders.length} orders.`);
}

generateMockData();
