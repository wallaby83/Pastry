import Carbon.HIToolbox

@MainActor
final class GlobalHotKey {
  typealias Handler = () -> Void

  private var hotKeyRef: EventHotKeyRef?
  private var eventHandlerRef: EventHandlerRef?
  private var handler: Handler?

  func register(keyCode: UInt32, modifiers: UInt32, handler: @escaping Handler) {
    unregister()
    self.handler = handler

    var spec = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard),
      eventKind: UInt32(kEventHotKeyPressed)
    )
    let selfPtr = Unmanaged.passUnretained(self).toOpaque()
    InstallEventHandler(
      GetApplicationEventTarget(),
      { _, _, userData in
        guard let userData else { return noErr }
        let me = Unmanaged<GlobalHotKey>.fromOpaque(userData).takeUnretainedValue()
        Task { @MainActor in me.handler?() }
        return noErr
      },
      1,
      &spec,
      selfPtr,
      &eventHandlerRef
    )

    let hotKeyID = EventHotKeyID(
      signature: OSType(0x50535452),
      id: 1
    )
    RegisterEventHotKey(
      keyCode,
      modifiers,
      hotKeyID,
      GetApplicationEventTarget(),
      0,
      &hotKeyRef
    )
  }

  func unregister() {
    if let ref = hotKeyRef {
      UnregisterEventHotKey(ref)
      hotKeyRef = nil
    }
    if let ref = eventHandlerRef {
      RemoveEventHandler(ref)
      eventHandlerRef = nil
    }
    handler = nil
  }

  deinit {
    if let ref = hotKeyRef {
      UnregisterEventHotKey(ref)
    }
    if let ref = eventHandlerRef {
      RemoveEventHandler(ref)
    }
  }
}
