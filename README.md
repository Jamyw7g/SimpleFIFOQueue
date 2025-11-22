# SimpleFIFOQueue

A lightweight, thread-safe, bounded FIFO queue for Swift, implemented using `pthread_mutex` for synchronization.

Ideal for producer-consumer scenarios where you need a fixed-size queue with guaranteed memory bounds and concurrency safety without relying on GCD serial queues.

## Features

- Fixed capacity (bounded queue)
- Thread-safe using `pthread_mutex_t`
- O(1) enqueue/dequeue in uncontended cases
- Throws on overflow instead of silently dropping elements
- Preserves pre-allocated capacity after `removeAll()`
- Pure Swift, no external dependencies