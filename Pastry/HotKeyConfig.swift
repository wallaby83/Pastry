import AppKit
import Carbon.HIToolbox

struct HotKeyConfig: Equatable {
  var keyCode: UInt32
  var carbonModifiers: UInt32
  var displayChar: String

  static let `default` = HotKeyConfig(
    keyCode: UInt32(kVK_ANSI_V),
    carbonModifiers: UInt32(cmdKey | optionKey),
    displayChar: "V"
  )

  var displayString: String {
    var s = ""
    if (carbonModifiers & UInt32(controlKey)) != 0 { s += "⌃" }
    if (carbonModifiers & UInt32(optionKey)) != 0 { s += "⌥" }
    if (carbonModifiers & UInt32(shiftKey)) != 0 { s += "⇧" }
    if (carbonModifiers & UInt32(cmdKey)) != 0 { s += "⌘" }
    s += displayChar
    return s
  }

  static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
    var m: UInt32 = 0
    if flags.contains(.command) { m |= UInt32(cmdKey) }
    if flags.contains(.option) { m |= UInt32(optionKey) }
    if flags.contains(.control) { m |= UInt32(controlKey) }
    if flags.contains(.shift) { m |= UInt32(shiftKey) }
    return m
  }
}
