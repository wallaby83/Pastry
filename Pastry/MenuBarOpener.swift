import AppKit

@MainActor
enum MenuBarOpener {
  static func toggle() {
    if let button = findStatusButton() {
      button.performClick(nil)
      return
    }
    print("⚠️ MenuBarOpener: status item not found")
    debugDump()
  }

  private static func findStatusButton() -> NSStatusBarButton? {
    for key in ["items", "_items"] {
      if let items = NSStatusBar.system.value(forKey: key) as? [NSStatusItem],
         let item = items.first(where: { $0.button != nil }),
         let button = item.button {
        return button
      }
    }

    for window in NSApp.windows {
      let className = NSStringFromClass(type(of: window))
      guard className.contains("StatusBar") || className.contains("MenuBarExtra") else { continue }
      if let item = window.value(forKey: "statusItem") as? NSStatusItem,
         let button = item.button {
        return button
      }
    }

    return nil
  }

  private static func debugDump() {
    print("--- NSApp.windows ---")
    for window in NSApp.windows {
      print(" • \(NSStringFromClass(type(of: window)))")
    }
  }
}
