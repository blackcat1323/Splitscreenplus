import Cocoa
import ApplicationServices
import Carbon

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var menu: NSMenu!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        // 1. Create Menu Bar status item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = "◫"
            // Make the icon look clean and centered
            button.font = NSFont.systemFont(ofSize: 18)
        }
        
        // 2. Build the menu
        buildMenu()
        
        // 3. Request accessibility permission and check status
        let _ = checkAccessibility(prompt: true)
        
        // 4. Register global hotkeys
        registerHotKeys()
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        HotKeyManager.unregisterAll()
    }
    
    // MARK: - Menu Setup
    
    func buildMenu() {
        menu = NSMenu()
        
        // Title item
        let titleItem = NSMenuItem(title: "SplitScreenPlus v1.0", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)
        
        // Permission Status item
        let isTrusted = checkAccessibility(prompt: false)
        let statusTitle = isTrusted ? "Status: Permission Granted" : "Status: Permission Required ⚠️"
        let statusItemMenu = NSMenuItem(title: statusTitle, action: nil, keyEquivalent: "")
        statusItemMenu.isEnabled = false
        menu.addItem(statusItemMenu)
        
        menu.addItem(NSMenuItem.separator())
        
        // Shortcuts Section
        let shortcutHeader = NSMenuItem(title: "Keyboard Shortcuts:", action: nil, keyEquivalent: "")
        shortcutHeader.isEnabled = false
        menu.addItem(shortcutHeader)
        
        let shortcuts = [
            "  ⌃A  →  Left Half",
            "  ⌃S  →  Right Half",
            "  ⌃D  →  Full Screen",
            "  ⌃E  →  Move to Next Monitor"
        ]
        
        for shortcut in shortcuts {
            let item = NSMenuItem(title: shortcut, action: nil, keyEquivalent: "")
            item.isEnabled = false
            menu.addItem(item)
        }
        
        menu.addItem(NSMenuItem.separator())
        
        // Check / Grant Permission button
        let permItem = NSMenuItem(title: "Check / Grant Permission...", action: #selector(checkPermissionClicked), keyEquivalent: "")
        permItem.target = self
        menu.addItem(permItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Quit button
        let quitItem = NSMenuItem(title: "Quit SplitScreenPlus", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem.menu = menu
    }
    
    // MARK: - Actions
    
    @objc func checkPermissionClicked() {
        let isTrusted = checkAccessibility(prompt: true)
        
        if isTrusted {
            let alert = NSAlert()
            alert.messageText = "Permission Granted"
            alert.informativeText = "SplitScreenPlus already has Accessibility permission to control windows."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
        } else {
            // If not trusted, let's open System Settings as fallback
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                NSWorkspace.shared.open(url)
            }
        }
        
        // Rebuild menu to update the status text
        buildMenu()
    }
    
    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    // MARK: - Helper Functions
    
    private func checkAccessibility(prompt: Bool) -> Bool {
        let options: NSDictionary = [
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt
        ]
        return AXIsProcessTrustedWithOptions(options)
    }
    
    private func registerHotKeys() {
        // Modifiers: controlKey = 4096
        let ctrl = UInt32(controlKey)
        
        // kVK_ANSI_A = 0
        HotKeyManager.register(keyCode: 0, modifiers: ctrl, id: 1) {
            print("Action: Resize Left")
            WindowManager.shared.resizeLeft()
        }
        
        // kVK_ANSI_S = 1
        HotKeyManager.register(keyCode: 1, modifiers: ctrl, id: 2) {
            print("Action: Resize Right")
            WindowManager.shared.resizeRight()
        }
        
        // kVK_ANSI_D = 2
        HotKeyManager.register(keyCode: 2, modifiers: ctrl, id: 3) {
            print("Action: Resize Maximize")
            WindowManager.shared.resizeMaximize()
        }
        
        // kVK_ANSI_E = 14
        HotKeyManager.register(keyCode: 14, modifiers: ctrl, id: 4) {
            print("Action: Move to Next Monitor")
            WindowManager.shared.moveToNextDisplay()
        }
    }
}
