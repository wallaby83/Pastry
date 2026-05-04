import Foundation
import Observation

extension Notification.Name {
  static let hotKeyConfigChanged = Notification.Name("hotKeyConfigChanged")
}

@Observable
@MainActor
final class HotKeySettings {
  static let shared = HotKeySettings()

  var current: HotKeyConfig

  private static let keyCodeKey = "hotkey.keyCode"
  private static let modifiersKey = "hotkey.modifiers"
  private static let displayCharKey = "hotkey.displayChar"

  private init() {
    let d = UserDefaults.standard
    if d.object(forKey: Self.keyCodeKey) != nil {
      current = HotKeyConfig(
        keyCode: UInt32(d.integer(forKey: Self.keyCodeKey)),
        carbonModifiers: UInt32(d.integer(forKey: Self.modifiersKey)),
        displayChar: d.string(forKey: Self.displayCharKey) ?? "?"
      )
    } else {
      current = .default
    }
  }

  func update(_ new: HotKeyConfig) {
    current = new
    save()
    NotificationCenter.default.post(name: .hotKeyConfigChanged, object: nil)
  }

  private func save() {
    let d = UserDefaults.standard
    d.set(Int(current.keyCode), forKey: Self.keyCodeKey)
    d.set(Int(current.carbonModifiers), forKey: Self.modifiersKey)
    d.set(current.displayChar, forKey: Self.displayCharKey)
  }
}
