# OrderSync - Enterprise Mock Backend

This is the mock REST API server for **OrderSync**, built using Node.js, Express, and TypeScript. It uses a local JSON file-based database for simplicity and offline-first matching requirements.

## Tech Stack
* **Runtime:** Node.js
* **Framework:** Express
* **Language:** TypeScript
* **Validation:** Zod
* **Logs:** Pino Logger
* **Security:** Helmet, CORS

---

## Folder Structure
```
server/
├── src/
│   ├── config/
│   ├── controllers/
│   │   ├── auth_controller.ts
│   │   └── order_controller.ts
│   ├── database/
│   │   ├── employees.json (Generated)
│   │   └── orders.json (Generated)
│   ├── middlewares/
│   │   └── error_handler.ts
│   ├── models/
│   ├── repositories/
│   │   ├── employee_repository.ts
│   │   └── order_repository.ts
│   ├── routes/
│   │   └── index.ts
│   ├── seed/
│   │   └── seed.ts
│   ├── services/
│   │   ├── auth_service.ts
│   │   └── order_service.ts
│   ├── types/
│   │   └── index.ts
│   ├── utils/
│   │   └── app_logger.ts
│   └── validators/
│       ├── auth_validator.ts
│       └── order_validator.ts
├── .env
├── tsconfig.json
└── package.json
```

---

## Setup & Running

### 1. Install dependencies
From the `server/` directory, run:
```bash
npm install
```

### 2. Seed Mock Database
Generates 5 mock employees and 150 realistic logistical orders:
```bash
npm run seed
```

### 3. Run in Development Mode
Starts the server with nodemon and ts-node on port `3000`:
```bash
npm run dev
```

---

## API Endpoints List

### Authentication
* **POST `/api/v1/login`**: Simple login check.
  * *Request Body:* `{"name": "Ajitesh"}`
  * *Response:* Employee profile.
* **GET `/api/v1/employees`**: Retrieve all mock employees.

### Orders
* **GET `/api/v1/orders`**: Get paginated and filtered list of orders.
  * *Filters:* `page`, `limit`, `status`, `search`, `employee`, `sortBy`, `sortOrder`.
  * *Example:* `/api/v1/orders?page=1&limit=5&status=Pending&search=Rohan`
* **GET `/api/v1/orders/:id`**: Get order detail.
* **PATCH `/api/v1/orders/:id`**: Update order status. Rejects invalid state transitions.
  * *Request Body:* `{"status": "Confirmed"}`
  * *Response:* Updated status, updatedAt, and incremented version.
