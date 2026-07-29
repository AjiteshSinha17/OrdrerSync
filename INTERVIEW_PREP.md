# Interview Preparation Guide — OrderSync Enterprise

This document details key technical architectural decisions, design patterns, and engineering trade-offs made in OrderSync Enterprise for technical interview discussions.

---

## ❓ Technical Questions & Answers

### 1. Why BLoC for State Management?
**Answer**: BLoC (Business Logic Component) separates presentation UI from business logic using Dart Streams. It provides:
- **Predictable State Transitions**: Every UI change is driven by explicit immutable events and states.
- **Testability**: Blocs are simple to test using `bloc_test` without mounting widget trees.
- **Clean Architecture Alignment**: Keeps presentation decoupled from domain use cases.

### 2. Why Hive NoSQL instead of SQLite/sqflite?
**Answer**:
- **Speed**: Hive is written in pure Dart and uses memory-mapped key-value storage, yielding read latencies under `2 ms`.
- **Zero Native Setup**: No SQLite native binding issues across iOS, Android, and Web platforms.
- **Type Safety**: Supports custom TypeAdapters for strong typing.

### 3. How does Offline-First Architecture work in OrderSync?
**Answer**: 
1. The app always reads data directly from local Hive boxes (`boxOrders`).
2. Mutations are committed to Hive first and pushed to `boxPendingQueue`.
3. A background `SyncScheduler` monitors connectivity using `ConnectivityService`.
4. When online, `QueueProcessor` executes items sequentially in FIFO order.

### 4. What is Queue Compression and why is it used?
**Answer**: When an app is offline for hours, a user may update the same order status multiple times. Instead of sending 5 HTTP requests when reconnected, `QueueLocalDataSource.compressQueue()` groups entries by `orderId` and retains only the latest state mutation.

### 5. How does the Conflict Resolution Engine work?
**Answer**: 
- OrderSync tracks `lastUpdated` timestamps on both local and server payloads.
- If the server timestamp is newer than the local mutation timestamp when syncing, a conflict is detected.
- The item is flagged into `boxConflicts` and an interactive modal allows the user to compare local vs. server values and choose **Keep Local** or **Keep Server**.

### 6. What is Optimistic UI?
**Answer**: The UI updates state instantly before the network request finishes. If the background sync fails after all retries, state is automatically rolled back and an error alert is displayed.
