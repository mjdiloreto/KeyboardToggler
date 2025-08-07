import Cocoa

class ThreeFingerRotationGestureRecognizer: NSObject {
    // Configuration
    private let rotationThreshold: Float = 0.3  // How much rotation is required to trigger (in radians)
    private let requiredFingerCount = 3        // Require exactly 3 fingers
    
    // State tracking
    private var isTracking = false
    private var gestureCallback: (() -> Void)?
    private var lastGestureTime: TimeInterval = 0
    private let gestureTimeout: TimeInterval = 1.0  // Seconds before accepting another gesture
    
    init(callback: @escaping () -> Void) {
        super.init()
        self.gestureCallback = callback
        setupGestureMonitoring()
    }
    
    private func setupGestureMonitoring() {
        // Monitor for touch events and rotation gestures
        NSEvent.addGlobalMonitorForEvents(matching: [.directTouch, .rotate]) { [weak self] event in
            guard let self = self else { return }
            
            if event.type == .rotate {
                self.handleRotation(event)
            } else if event.type == .directTouch {
                self.handleTouches(event)
            }
        }
    }
    
    private func handleTouches(_ event: NSEvent) {
        let touches = event.allTouches()
        
        // Check if we have exactly the required number of fingers
        if touches.count == requiredFingerCount {
            // If we're not already tracking, start tracking this gesture
            if !isTracking {
                isTracking = true
                print("Detected three fingers - tracking started")
            }
        } else {
            // Reset tracking if finger count changes
            if isTracking {
                isTracking = false
                print("Finger count changed - tracking reset")
            }
        }
    }
    
    private func handleRotation(_ event: NSEvent) {
        guard isTracking else { return }
        
        // Get current rotation value - this is in radians
        let rotation = abs(event.rotation)  // event.rotation is Float
        
        // Check time since last gesture to prevent accidental double triggers
        let currentTime = ProcessInfo.processInfo.systemUptime
        let timeSinceLastGesture = currentTime - lastGestureTime
        
        // Detect if rotation exceeds threshold (and enough time has passed since last trigger)
        if rotation >= rotationThreshold && timeSinceLastGesture > gestureTimeout {
            print("Rotation gesture detected: \(rotation) radians")
            
            // We've detected the rotation gesture!
            gestureCallback?()
            
            // Update last gesture time
            lastGestureTime = currentTime
            
            // Reset tracking
            isTracking = false
        }
        
        // Handle gesture ending
        if event.phase == NSEvent.Phase.ended {
            isTracking = false
            print("Rotation gesture ended")
        }
    }
}
