import Carbon
import Cocoa

class HotKeyManager {
    static var callbacks: [UInt32: () -> Void] = [:]
    private static var hotKeyRefs: [EventHotKeyRef] = []
    private static var isEventHandlerSetup = false
    
    // Signature: 'SSP+' in hex (SplitScreenPlus)
    private static let hotKeySignature: OSType = 0x5353502b
    
    static func register(keyCode: UInt32, modifiers: UInt32, id: UInt32, handler: @escaping () -> Void) {
        // Set up the event handler once
        setupEventHandler()
        
        callbacks[id] = handler
        
        var hotKeyRef: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: hotKeySignature, id: id)
        
        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        
        if status == noErr, let ref = hotKeyRef {
            hotKeyRefs.append(ref)
            print("Hotkey \(id) registered successfully (Keycode: \(keyCode), Modifiers: \(modifiers))")
        } else {
            print("Failed to register hotkey \(id). Status: \(status)")
        }
    }
    
    private static func setupEventHandler() {
        guard !isEventHandlerSetup else { return }
        isEventHandlerSetup = true
        
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        
        let handlerCallback: EventHandlerUPP = { (nextHandler, event, userData) -> OSStatus in
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            
            if status == noErr {
                let id = hotKeyID.id
                if let callback = HotKeyManager.callbacks[id] {
                    DispatchQueue.main.async {
                        callback()
                    }
                }
            }
            
            return noErr
        }
        
        InstallEventHandler(GetApplicationEventTarget(), handlerCallback, 1, &eventType, nil, nil)
    }
    
    static func unregisterAll() {
        for ref in hotKeyRefs {
            UnregisterEventHotKey(ref)
        }
        hotKeyRefs.removeAll()
        callbacks.removeAll()
    }
}
