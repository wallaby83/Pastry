import AppKit
import Carbon.HIToolbox

@MainActor
enum PasteSimulator {
  static func paste(text: String, monitor: ClipboardMonitor) {
    monitor.copyToPasteboard(text)
    let prev = PreviousAppHolder.shared.app
    MenuBarOpener.toggle()
    prev?.activate()
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
      postCmdV()
    }
  }

  private static func postCmdV() {
    let src = CGEventSource(stateID: .combinedSessionState)
    let keyV = CGKeyCode(kVK_ANSI_V)
    guard let down = CGEvent(keyboardEventSource: src, virtualKey: keyV, keyDown: true),
          let up = CGEvent(keyboardEventSource: src, virtualKey: keyV, keyDown: false)
    else { return }
    down.flags = .maskCommand
    up.flags = .maskCommand
    down.post(tap: .cghidEventTap)
    up.post(tap: .cghidEventTap)
  }
}
