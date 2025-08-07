import Cocoa

class AppDelegate: NSObject, NSApplicationDelegate {
    // UI elements
    private var statusItem: NSStatusItem!
    private var menu: NSMenu!
    
    // Core functionality
    private var keyboardController: KeyboardController!
    private var gestureRecognizer: ThreeFingerRotationGestureRecognizer!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // Initialize controllers
        setupKeyboardController()
        setupGestureRecognizer()
        
        // Set up the status bar item
        setupStatusItem()
        
        // Check for accessibility permissions
        checkPermissions()
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        // Make sure keyboard is enabled when app quits
        keyboardController.enableKeyboard()
    }
    
    private func setupKeyboardController() {
        keyboardController = KeyboardController()
        
        // Set up status callback
        keyboardController.statusCallback = { [weak self] isDisabled in
            self?.updateStatusItemUI(isDisabled: isDisabled)
        }
    }
    
    private func setupGestureRecognizer() {
        // Initialize the gesture recognizer with our toggle callback
        gestureRecognizer = ThreeFingerRotationGestureRecognizer { [weak self] in
            // This will be called when the gesture is detected
            self?.toggleKeyboard()
        }
    }
    
    private func setupStatusItem() {
        // Create the status item in the menu bar
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        // Create menu
        menu = NSMenu()
        
        // Add menu items
        menu.addItem(NSMenuItem(title: "Toggle Keyboard", action: #selector(toggleKeyboard), keyEquivalent: "t"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Check Permissions", action: #selector(checkPermissions), keyEquivalent: "p"))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        
        // Set initial UI
        updateStatusItemUI(isDisabled: false)
        
        // Associate menu with status item
        statusItem.menu = menu
    }
    
    private func updateStatusItemUI(isDisabled: Bool) {
        // Update the status item appearance based on keyboard state
        if let button = statusItem.button {
            if isDisabled {
                button.title = "⌨️❌"
                button.toolTip = "Keyboard is disabled - Three-finger rotation to enable"
            } else {
                button.title = "⌨️"
                button.toolTip = "Keyboard is enabled - Three-finger rotation to disable"
            }
        }
    }
    
    @objc private func toggleKeyboard() {
        keyboardController.toggleKeyboard()
    }
    
    @objc private func checkPermissions() {
        // Request accessibility permissions if not already granted
        if !keyboardController.checkAccessibilityPermissions() {
            let alert = NSAlert()
            alert.messageText = "Accessibility Permissions Required"
            alert.informativeText = "This app needs accessibility permissions to control keyboard input. Please grant permission in System Preferences > Security & Privacy > Privacy > Accessibility."
            alert.alertStyle = .warning
            alert.addButton(withTitle: "Open System Preferences")
            alert.addButton(withTitle: "Cancel")
            
            if alert.runModal() == .alertFirstButtonReturn {
                // Open the Security & Privacy preferences
                NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
            }
        } else {
            // Permissions already granted
            let alert = NSAlert()
            alert.messageText = "Permissions Granted"
            alert.informativeText = "Accessibility permissions are already granted. The app should work correctly."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}
