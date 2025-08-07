#!/bin/bash
set -e

# Configuration
APP_NAME="KeyboardToggler"
PROJECT_DIR=$(pwd)
BUILD_DIR="$PROJECT_DIR/Build"
APP_BUNDLE_DIR="$BUILD_DIR/$APP_NAME.app"

# Create build directory
mkdir -p "$BUILD_DIR"
mkdir -p "$APP_BUNDLE_DIR/Contents/MacOS"
mkdir -p "$APP_BUNDLE_DIR/Contents/Resources"

echo "Compiling $APP_NAME..."

# Check if Swift is installed
if ! command -v swiftc &> /dev/null; then
    echo "❌ Error: Swift compiler not found"
    echo "Please install Xcode command line tools with: xcode-select --install"
    exit 1
fi

# Copy Info.plist
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_BUNDLE_DIR/Contents/"

# Compile Swift files
echo "Compiling Swift sources..."
swiftc -swift-version 5 \
       -target x86_64-apple-macosx10.15 \
       -sdk "$(xcrun --sdk macosx --show-sdk-path)" \
       -framework Cocoa \
       -framework CoreGraphics \
       -O \
       -o "$APP_BUNDLE_DIR/Contents/MacOS/$APP_NAME" \
       "$PROJECT_DIR/Sources/main.swift" \
       "$PROJECT_DIR/Sources/AppDelegate.swift" \
       "$PROJECT_DIR/Sources/KeyboardController.swift" \
       "$PROJECT_DIR/Sources/ThreeFingerRotationGestureRecognizer.swift"

# Check if compile succeeded
if [ $? -ne 0 ]; then
    echo "❌ Compilation failed!"
    exit 1
fi

echo "✅ Compilation successful!"
echo "📱 App bundle created at: $APP_BUNDLE_DIR"

# Create application shortcut
echo "📎 Creating application shortcut..."
mkdir -p "$HOME/Applications"
ln -sf "$APP_BUNDLE_DIR" "$HOME/Applications/$APP_NAME.app"

echo ""
echo "🚀 To run the app, execute:"
echo "open \"$APP_BUNDLE_DIR\""
echo ""
echo "⚠️ Note: When first running the app, you will need to grant Accessibility permissions in:"
echo "System Preferences > Security & Privacy > Privacy > Accessibility"
echo ""
echo "📝 Usage instructions:"
echo "- Look for the ⌨️ icon in your menu bar"
echo "- Use a three-finger rotation gesture to toggle keyboard input on/off"
echo "- You can also toggle via the menu bar icon"
