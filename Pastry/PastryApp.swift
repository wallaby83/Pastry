//
//  PastryApp.swift
//  Pastry
//
//  Created by 왈라비 on 4/17/26.
//

import SwiftUI

@main
struct PastryApp: App {
  private let monitor = ClipboardMonitor()
  private let hotKey = GlobalHotKey()

  init() {
    let trusted = AccessibilityHelper.ensureTrusted()
    print("Accessibility trusted=\(trusted)")

    applyHotKey()

    NotificationCenter.default.addObserver(
      forName: .hotKeyConfigChanged,
      object: nil,
      queue: .main
    ) { [hotKey] _ in
      Task { @MainActor in
        let cfg = HotKeySettings.shared.current
        hotKey.unregister()
        hotKey.register(keyCode: cfg.keyCode, modifiers: cfg.carbonModifiers) {
          PreviousAppHolder.shared.capture()
          MenuBarOpener.toggle()
        }
      }
    }
  }

  private func applyHotKey() {
    let cfg = HotKeySettings.shared.current
    hotKey.register(keyCode: cfg.keyCode, modifiers: cfg.carbonModifiers) {
      PreviousAppHolder.shared.capture()
      MenuBarOpener.toggle()
    }
  }

  var body: some Scene {
    MenuBarExtra {
      ContentView(monitor: monitor)
    } label: {
      Image(systemName: "bolt.fill")
    }
    .menuBarExtraStyle(.window)
  }
}
