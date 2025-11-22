//
//  SimpleFIFOQueue.swift
//
//  Created by wuyaoping on 2025/11/22.
//

import Foundation

enum QueueError: Error, Equatable {
    case full
    case invalidCap(Int)
}

/// A thread-safe bounded FIFO queue implemented with pthread mutex.
final class SimpleFIFOQueue<Element>: @unchecked Sendable {
    
    private var container: [Element]
    private let cap: Int
    
    private var mtx = pthread_mutex_t()
    
    /// Initializes a queue with the given maximum capacity.
    /// - Parameter capacity: Maximum number of elements the queue can hold.
    /// - Throws: `QueueError.invalidCap` if capacity ≤ 0.
    init(capacity: Int) throws {
        guard capacity > 0 else {
            throw QueueError.invalidCap(capacity)
        }
        cap = capacity
        container = [Element]()
        container.reserveCapacity(capacity)
        pthread_mutex_init(&mtx, nil)
    }
    
    deinit {
        pthread_mutex_destroy(&mtx)
    }
    
    /// Adds an element to the tail of the queue.
    /// - Parameter ele: Element to enqueue.
    /// - Throws: `QueueError.full` if the queue is already at capacity.
    func enqueue(ele: Element) throws {
        var error: Error?
        
        pthread_mutex_lock(&mtx)
        if container.count == cap {
            error = QueueError.full
        } else {
            container.append(ele)
        }
        pthread_mutex_unlock(&mtx)
        
        if let error {
            throw error
        }
    }
    
    /// Returns the head element without removing it.
    /// - Returns: The front element, or `nil` if the queue is empty.
    func peek() -> Element? {
        pthread_mutex_lock(&mtx)
        let head = container.first
        pthread_mutex_unlock(&mtx)
        return head
    }
    
    /// Removes and returns the head element.
    /// - Returns: The dequeued element, or `nil` if the queue is empty.
    func dequeue() -> Element? {
        var ele: Element?
        pthread_mutex_lock(&mtx)
        if !container.isEmpty {
            ele = container.removeFirst()
        }
        pthread_mutex_unlock(&mtx)
        return ele
    }
    
    /// Removes all elements from the queue while preserving the pre-allocated capacity.
    func removeAll() {
        pthread_mutex_lock(&mtx)
        container.removeAll(keepingCapacity: true)
        pthread_mutex_unlock(&mtx)
    }
    
    /// Indicates whether the queue has reached its capacity.
    var isFull: Bool {
        pthread_mutex_lock(&mtx)
        let full = container.count == cap
        pthread_mutex_unlock(&mtx)
        return full
    }
    
    /// Indicates whether the queue contains no elements.
    var isEmpty: Bool {
        pthread_mutex_lock(&mtx)
        let empty = container.count == 0
        pthread_mutex_unlock(&mtx)
        return empty
    }
    
    /// Current number of elements in the queue.
    var count: Int {
        pthread_mutex_lock(&mtx)
        let c = container.count
        pthread_mutex_unlock(&mtx)
        return c
    }
}