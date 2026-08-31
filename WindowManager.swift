import Cocoa
import ApplicationServices

class WindowManager {
    static let shared = WindowManager()
    
    private init() {}
    
    // MARK: - Core Window Actions
    
    func resizeLeft() {
        guard let window = getFocusedWindow() else { return }
        guard let frame = getWindowFrame(window: window) else { return }
        guard let screen = getActiveScreen(for: frame) else { return }
        let visibleFrame = getCarbonVisibleFrame(for: screen)
        
        let newFrame = CGRect(
            x: visibleFrame.origin.x,
            y: visibleFrame.origin.y,
            width: visibleFrame.size.width / 2,
            height: visibleFrame.size.height
        )
        setWindowFrame(window: window, frame: newFrame)
    }
    
    func resizeRight() {
        guard let window = getFocusedWindow() else { return }
        guard let frame = getWindowFrame(window: window) else { return }
        guard let screen = getActiveScreen(for: frame) else { return }
        let visibleFrame = getCarbonVisibleFrame(for: screen)
        
        let newFrame = CGRect(
            x: visibleFrame.origin.x + visibleFrame.size.width / 2,
            y: visibleFrame.origin.y,
            width: visibleFrame.size.width / 2,
            height: visibleFrame.size.height
        )
        setWindowFrame(window: window, frame: newFrame)
    }
    
    func resizeMaximize() {
        guard let window = getFocusedWindow() else { return }
        guard let frame = getWindowFrame(window: window) else { return }
        guard let screen = getActiveScreen(for: frame) else { return }
        let visibleFrame = getCarbonVisibleFrame(for: screen)
        
        let newFrame = CGRect(
            x: visibleFrame.origin.x,
            y: visibleFrame.origin.y,
            width: visibleFrame.size.width,
            height: visibleFrame.size.height
        )
        setWindowFrame(window: window, frame: newFrame)
    }
    
    func moveToNextDisplay() {
        guard let window = getFocusedWindow() else { return }
        guard let frame = getWindowFrame(window: window) else { return }
        
        let screens = NSScreen.screens
        guard screens.count > 1 else {
            print("Only one screen detected. Cannot move window to next display.")
            return
        }
        
        guard let currentScreen = getActiveScreen(for: frame) else { return }
        
        // Find index of current screen
        guard let currentIndex = screens.firstIndex(of: currentScreen) else { return }
        let nextIndex = (currentIndex + 1) % screens.count
        let nextScreen = screens[nextIndex]
        
        let currentScreenVisible = getCarbonVisibleFrame(for: currentScreen)
        let nextScreenVisible = getCarbonVisibleFrame(for: nextScreen)
        
        // Calculate relative position and size in percent
        let relX = (frame.origin.x - currentScreenVisible.origin.x) / currentScreenVisible.size.width
        let relY = (frame.origin.y - currentScreenVisible.origin.y) / currentScreenVisible.size.height
        let relW = frame.size.width / currentScreenVisible.size.width
        let relH = frame.size.height / currentScreenVisible.size.height
        
        // Compute new coordinates on target screen
        let newFrame = CGRect(
            x: nextScreenVisible.origin.x + relX * nextScreenVisible.size.width,
            y: nextScreenVisible.origin.y + relY * nextScreenVisible.size.height,
            width: relW * nextScreenVisible.size.width,
            height: relH * nextScreenVisible.size.height
        )
        
        setWindowFrame(window: window, frame: newFrame)
    }
    
    // MARK: - Helper Functions
    
    private func getFocusedWindow() -> AXUIElement? {
        guard let frontmostApp = NSWorkspace.shared.frontmostApplication else {
            print("No frontmost application found")
            return getSystemWideFocusedWindow()
        }
        
        let pid = frontmostApp.processIdentifier
        let appElement = AXUIElementCreateApplication(pid)
        
        var focusedWindow: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(appElement, kAXFocusedWindowAttribute as CFString, &focusedWindow)
        
        if error == .success, let window = focusedWindow {
            return (window as! AXUIElement)
        } else {
            // Fallback to system wide focused window
            return getSystemWideFocusedWindow()
        }
    }
    
    private func getSystemWideFocusedWindow() -> AXUIElement? {
        let systemWide = AXUIElementCreateSystemWide()
        var systemFocusedWindow: CFTypeRef?
        let error = AXUIElementCopyAttributeValue(systemWide, kAXFocusedWindowAttribute as CFString, &systemFocusedWindow)
        if error == .success, let window = systemFocusedWindow {
            return (window as! AXUIElement)
        }
        return nil
    }
    
    private func getWindowFrame(window: AXUIElement) -> CGRect? {
        var positionValue: CFTypeRef?
        var sizeValue: CFTypeRef?
        
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionValue) == .success,
              AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeValue) == .success else {
            return nil
        }
        
        var point = CGPoint.zero
        var size = CGSize.zero
        
        guard AXValueGetValue(positionValue as! AXValue, .cgPoint, &point) &&
              AXValueGetValue(sizeValue as! AXValue, .cgSize, &size) else {
            return nil
        }
        
        return CGRect(origin: point, size: size)
    }
    
    private func setWindowFrame(window: AXUIElement, frame: CGRect) {
        var origin = frame.origin
        var size = frame.size
        
        guard let positionValue = AXValueCreate(.cgPoint, &origin),
              let sizeValue = AXValueCreate(.cgSize, &size) else {
            print("Failed to create AXValue for position/size")
            return
        }
        
        // Perform bounds/set operations. 
        // Set position, then size, then position again to bypass screen edge limits during transition.
        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
        AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, sizeValue)
        AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, positionValue)
    }
    
    private func cocoaToCarbon(cocoaRect: CGRect, primaryScreenHeight: CGFloat) -> CGRect {
        return CGRect(
            x: cocoaRect.origin.x,
            y: primaryScreenHeight - (cocoaRect.origin.y + cocoaRect.size.height),
            width: cocoaRect.size.width,
            height: cocoaRect.size.height
        )
    }
    
    private func getActiveScreen(for windowFrame: CGRect) -> NSScreen? {
        let screens = NSScreen.screens
        guard !screens.isEmpty else { return nil }
        
        let primaryScreenHeight = screens[0].frame.height
        
        var bestScreen: NSScreen? = nil
        var maxOverlapArea: CGFloat = -1
        
        for screen in screens {
            let screenCarbonFrame = cocoaToCarbon(cocoaRect: screen.frame, primaryScreenHeight: primaryScreenHeight)
            let intersection = screenCarbonFrame.intersection(windowFrame)
            let overlapArea = intersection.width * intersection.height
            
            if overlapArea > maxOverlapArea {
                maxOverlapArea = overlapArea
                bestScreen = screen
            }
        }
        
        return bestScreen ?? NSScreen.main
    }
    
    private func getCarbonVisibleFrame(for screen: NSScreen) -> CGRect {
        let screens = NSScreen.screens
        let primaryScreenHeight = screens.first?.frame.height ?? 0
        return cocoaToCarbon(cocoaRect: screen.visibleFrame, primaryScreenHeight: primaryScreenHeight)
    }
}
