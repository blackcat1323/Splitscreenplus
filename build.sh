#!/bin/bash
set -e

# Define directories
APP_DIR="SplitScreenPlus.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"

echo "Building SplitScreenPlus..."

# Create directory structure
mkdir -p "$MACOS_DIR"

# Compile Swift files using a local module cache to prevent sandbox permission errors
swiftc -O -module-cache-path .module_cache -o "$MACOS_DIR/SplitScreenPlus" main.swift AppDelegate.swift WindowManager.swift HotKeyManager.swift

# Copy Info.plist
cp Info.plist "$CONTENTS_DIR/"

# Make binary executable
chmod +x "$MACOS_DIR/SplitScreenPlus"

echo "SplitScreenPlus.app built successfully!"
echo "You can launch the app using: open SplitScreenPlus.app"
