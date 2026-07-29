# Architecture Overview — OrderSync Enterprise

## Clean Architecture Layers

OrderSync is structured around Clean Architecture principles:

### 1. Presentation Layer (`lib/features/<feature>/presentation/`)
- **Pages**: Top-level Flutter widgets responsible for routing and page structure.
- **Widgets**: Reusable UI components styled with Material 3 glassmorphism design tokens.
- **Blocs**: State management components emitting immutable state classes in response to UI events.

### 2. Domain Layer (`lib/features/<feature>/domain/`)
- **Entities**: Core business models completely decoupled from JSON or database adapters.
- **Repositories (Interfaces)**: Contracts defining data retrieval and update operations.
- **Use Cases**: Pure single-responsibility business rules (e.g. `GetOrders`, `UpdateOrderStatus`).

### 3. Data Layer (`lib/features/<feature>/data/`)
- **Models**: Data transfer objects (DTOs) with JSON serialization and Hive TypeAdapters.
- **Data Sources**:
  - `OrderLocalDataSource`: High-speed local Hive box operations.
  - `OrderRemoteDataSource`: Dio HTTP client network requests to REST API backend.
- **Repositories (Implementations)**: Orchestrate local-first strategies, offline queueing, and network fallback logic.

---

## Data Flow Diagram

```
[User Action] ──> [BLoC Event] ──> [UseCase Execution]
                                           │
                                           ▼
                                 [RepositoryImpl]
                                   /          \
                                  /            \
                       [Local Hive Box]     [QueueProcessor]
                         (Instant UI)              │
                                                   ▼
                                         [Remote Dio API]
```
