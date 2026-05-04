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

  var body: some Scene {
    MenuBarExtra {
      ContentView(monitor: monitor)
    } label: {
      Image(systemName: "bolt.fill")
    }
    .menuBarExtraStyle(.window)
  }
}
