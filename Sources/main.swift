import Cocoa

// Create application
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

// Run application
_ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
