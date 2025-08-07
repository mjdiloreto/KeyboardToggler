import Cocoa

class KeyboardController {
    // Keep track of the event tap
    private var eventTap: CFMachPort?
    // Track whether keyboard is currently disabled
    private(set) var isKeyboardDisabled = false
    
    // Callback for status updates
    var statusCallback: ((Bool) -> Void)?
    
    deinit {
        // Make sure we clean up the event tap when this object is deallocated
        enableKeyboard()
    }
    
    func toggleKeyboard() {
        if isKeyboardDisabled {
            enableKeyboard()
        } else {
            disableKeyboard()
        }
    }
    
    func disableKeyboard() {
        // Don't create another event tap if one exists
        guard eventTap == nil else { return }
        
        // Create an event tap that intercepts all keyboard events
        let eventMask = (1 << CGEventType.keyDown.rawValue) | (1 << CGEventType.keyUp.rawValue)
        
        // Create a callback function that will handle keyboard events
        guard let eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,         // Tap at the session level (current user)
            place: .headInsertEventTap,      // Insert at the head (intercept before delivery)
            options: .defaultTap,            // Use default options
            eventsOfInterest: CGEventMask(eventMask),  // Keyboard events only
            callback: { (proxy, type, event, refcon) -> Unmanaged<CGEvent>? in
                // Simply return nil to block the event from being delivered
                return nil
            },
            userInfo: nil                    // No user info needed
        ) else {
            print("Failed to create event tap - make sure Accessibility permissions are granted")
            return
        }
        
        // Store the event tap
        self.eventTap = eventTap
        
        // Create a run loop source from the event tap
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        
        // Add the run loop source to the current run loop
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        
        // Enable the event tap
        CGEvent.tapEnable(tap: eventTap, enable: true)
        
        // Update state
        isKeyboardDisabled = true
        statusCallback?(true)
        
        print("Keyboard input disabled")
    }
    
    func enableKeyboard() {
        // Check if we have an event tap to disable
        guard let eventTap = eventTap else { return }
        
        // Disable the event tap
        CGEvent.tapEnable(tap: eventTap, enable: false)
        
        // Update the reference
        self.eventTap = nil
        
        // Update state
        isKeyboardDisabled = false
        statusCallback?(false)
        
        print("Keyboard input enabled")
    }
    
    // Helper method to check if accessibility permissions are granted
    func checkAccessibilityPermissions() -> Bool {
        let checkOptPrompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue()
        let options = [checkOptPrompt: true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }
}
