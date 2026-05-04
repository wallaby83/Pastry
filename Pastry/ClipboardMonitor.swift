import AppKit
import Observation

@Observable
final class ClipboardMonitor {
  var history: [String] = []

  private var lastChangeCount: Int = 0

  private let storeURL = URL.applicationSupportDirectory
    .appendingPathComponent("clipboard_history.json")

  private var maxCount: Int {
    let stored = UserDefaults.standard.integer(forKey: "maxHistoryCount")
    return stored == 0 ? 50 : stored
  }

  init() {
    try? FileManager.default.createDirectory(
      at: storeURL.deletingLastPathComponent(),
      withIntermediateDirectories: true
    )
    load()
    trim()
    lastChangeCount = NSPasteboard.general.changeCount
    Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
      self.check()
    }
  }

  func copyToPasteboard(_ text: String) {
    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.setString(text, forType: .string)
  }

  func clear() {
    history.removeAll()
    save()
  }

  private func trim() {
    while history.count > maxCount {
      history.removeLast()
    }
  }

  private func check() {
    let pasteboard = NSPasteboard.general
    if pasteboard.changeCount == lastChangeCount {
      return
    }
    lastChangeCount = pasteboard.changeCount
    if let text = pasteboard.string(forType: .string) {
      if history.first == text {
        return
      }
      if let existing = history.firstIndex(of: text) {
        history.remove(at: existing)
      }
      history.insert(text, at: 0)
      trim()
      save()
      print("📋 복사됨: \(text)")
    }
  }

  private func save() {
    if let data = try? JSONEncoder().encode(history) {
      try? data.write(to: storeURL)
    }
  }

  private func load() {
    if let data = try? Data(contentsOf: storeURL) {
      if let decoded = try? JSONDecoder().decode([String].self, from: data) {
        history = decoded
      }
    }
  }
}
