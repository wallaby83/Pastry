//
//  PastryApp.swift
//  Pastry
//
//  Created by 왈라비 on 4/17/26.
//

import SwiftUI
import Carbon.HIToolbox

@main
struct PastryApp: App {
  private let monitor = ClipboardMonitor()
  private let hotKey = GlobalHotKey()

  init() {
    let trusted = AccessibilityHelper.ensureTrusted()
    print("Accessibility trusted=\(trusted)")

    hotKey.register(
      keyCode: UInt32(kVK_ANSI_V),
      modifiers: UInt32(cmdKey | optionKey)
    ) {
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
