import AppKit

@MainActor
final class PreviousAppHolder {
  static let shared = PreviousAppHolder()
  var app: NSRunningApplication?

  private init() {}

  func capture() {
    let front = NSWorkspace.shared.frontmostApplication
    if front?.bundleIdentifier == Bundle.main.bundleIdentifier {
      return
    }
    app = front
  }
}
