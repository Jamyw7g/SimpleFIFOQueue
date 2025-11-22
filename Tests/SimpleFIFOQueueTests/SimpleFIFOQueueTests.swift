import Testing
import Foundation
@testable import SimpleFIFOQueue

@Suite("SimpleFIFOQueue Tests")
struct SimpleFIFOQueueTests {
    
    @Test("Initialization succeeds with positive capacity")
    func initValidCapacity() throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 5)
        #expect(queue.count == 0)
        #expect(queue.isEmpty == true)
        #expect(queue.isFull == false)
    }
    
    @Test("Initialization throws for non-positive capacity")
    func initInvalidCapacity() {
        #expect(throws: QueueError.invalidCap(0)) {
            try SimpleFIFOQueue<Int>(capacity: 0)
        }
        #expect(throws: QueueError.invalidCap(-10)) {
            try SimpleFIFOQueue<Int>(capacity: -10)
        }
    }
    
    @Test("Enqueue and dequeue basic FIFO order")
    func fifoOrder() throws {
        let queue = try SimpleFIFOQueue<String>(capacity: 3)
        try queue.enqueue(ele: "A")
        try queue.enqueue(ele: "B")
        try queue.enqueue(ele: "C")
        
        #expect(queue.dequeue() == "A")
        #expect(queue.dequeue() == "B")
        #expect(queue.dequeue() == "C")
        #expect(queue.dequeue() == nil)
    }
    
    @Test("Peek returns head without removing")
    func peek() throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 2)
        try queue.enqueue(ele: 42)
        #expect(queue.peek() == 42)
        #expect(queue.peek() == 42) // still there
        #expect(queue.count == 1)
    }
    
    @Test("Enqueue throws when full")
    func enqueueWhenFull() throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 1)
        try queue.enqueue(ele: 1)
        #expect(queue.isFull == true)
        #expect(throws: QueueError.full) {
            try queue.enqueue(ele: 2)
        }
    }
    
    @Test("isFull and isEmpty reflect correct state")
    func stateProperties() throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 2)
        #expect(queue.isEmpty == true)
        #expect(queue.isFull == false)
        
        try queue.enqueue(ele: 1)
        #expect(queue.isEmpty == false)
        #expect(queue.isFull == false)
        
        try queue.enqueue(ele: 2)
        #expect(queue.isFull == true)
        
        _ = queue.dequeue()
        #expect(queue.isFull == false)
    }
    
    @Test("removeAll clears queue and preserves capacity")
    func removeAll() throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 3)
        try queue.enqueue(ele: 1)
        try queue.enqueue(ele: 2)
        
        queue.removeAll()
        #expect(queue.isEmpty == true)
        #expect(queue.count == 0)
        #expect(queue.isFull == false)
        
        // Capacity reservation should still be there (internal detail, but behavior remains fast)
        try queue.enqueue(ele: 99)
        #expect(queue.peek() == 99)
    }
    
    @Test("Thread safety - concurrent enqueue/dequeue", arguments: [100, 500, 1000])
    func concurrentAccess(iterations: Int) throws {
        let queue = try SimpleFIFOQueue<Int>(capacity: 50)
        let group = DispatchGroup()
        
        // Producer
        DispatchQueue.global().async {
            group.enter()
            for i in 0..<iterations {
                while true {
                    do {
                        try queue.enqueue(ele: i)
                        break
                    } catch QueueError.full {
                        Thread.sleep(forTimeInterval: 0.0001)
                    } catch {
                        fatalError("Unexpected error: \(error)")
                    }
                }
            }
            group.leave()
        }
        
        // Consumer
        DispatchQueue.global().async {
            group.enter()
            var seen = Set<Int>()
            while seen.count < iterations {
                if let value = queue.dequeue() {
                    seen.insert(value)
                } else {
                    Thread.sleep(forTimeInterval: 0.0001)
                }
            }
            group.leave()
        }
        
        let result = group.wait(timeout: .now() + 10)
        #expect(result == .success)
    }
}
