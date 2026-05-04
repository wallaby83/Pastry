import ApplicationServices

enum AccessibilityHelper {
  @discardableResult
  static func ensureTrusted(prompt: Bool = true) -> Bool {
    let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue()
    let options: CFDictionary = [key: prompt] as CFDictionary
    return AXIsProcessTrustedWithOptions(options)
  }
}
