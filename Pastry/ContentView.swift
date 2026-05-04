//
//  ContentView.swift
//  Pastry
//
//  Created by 왈라비 on 4/17/26.
//

import SwiftUI
import AppKit

struct ContentView: View {
  let monitor: ClipboardMonitor
  @State private var query = ""
  @State private var keyMonitor: Any?
  @State private var isRecording = false
  @State private var isAccessibilityTrusted: Bool = AccessibilityHelper.ensureTrusted(prompt: false)
  @AppStorage("maxHistoryCount") private var maxCount: Int = 50

  var filteredHistory: [String] {
    if query.isEmpty {
      return monitor.history
    }
    return monitor.history.filter { text in
      text.localizedCaseInsensitiveContains(query)
    }
  }

  var body: some View {
    VStack(alignment: .center, spacing: 0) {
      Text("클립보드 히스토리")
        .font(.headline)
        .padding()

      if !isAccessibilityTrusted {
        accessibilityBanner
      }

      TextField("검색...", text: $query)
        .textFieldStyle(.roundedBorder)
        .padding(.horizontal)
        .padding(.bottom, 8)

      if filteredHistory.isEmpty {
        Text(query.isEmpty ? "아직 복사된 내용이 없어요" : "검색 결과 없음")
          .foregroundStyle(.secondary)
          .padding()
        Spacer()
      } else {
        List(Array(filteredHistory.enumerated()), id: \.element) { idx, text in
          Button {
            PasteSimulator.paste(text: text, monitor: monitor)
          } label: {
            HStack {
              Text(text)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
              if idx < 9 {
                Text("⌘\(idx + 1)")
                  .font(.caption.monospaced())
                  .foregroundStyle(.secondary)
              }
            }
          }
          .buttonStyle(.plain)
        }
      }

      Divider()

      VStack(spacing: 8) {
        HotKeyRecorder(isRecording: $isRecording)
        Stepper("최대 \(maxCount) 개 보관", value: $maxCount, in: 10...500, step: 10)
        HStack {
          Button("전체 삭제", role: .destructive) {
            monitor.clear()
          }
          Spacer()
          Button("앱 종료") {
            NSApplication.shared.terminate(nil)
          }
        }
      }
      .padding()
    }
    .frame(width: 320, height: 480)
    .onAppear {
      installKeyMonitor()
      isAccessibilityTrusted = AccessibilityHelper.ensureTrusted(prompt: false)
    }
    .onDisappear {
      removeKeyMonitor()
      isRecording = false
    }
    .onChange(of: isRecording) { _, _ in
      removeKeyMonitor()
      installKeyMonitor()
    }
  }

  private var accessibilityBanner: some View {
    HStack(spacing: 8) {
      Image(systemName: "exclamationmark.triangle.fill")
        .foregroundStyle(.orange)
      VStack(alignment: .leading, spacing: 2) {
        Text("자동 붙여넣기 권한 필요")
          .font(.caption.bold())
        Text("손쉬운 사용에서 Pastry 허용")
          .font(.caption2)
          .foregroundStyle(.secondary)
      }
      Spacer()
      Button("열기") {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
          NSWorkspace.shared.open(url)
        }
      }
      .controlSize(.small)
    }
    .padding(8)
    .background(Color.orange.opacity(0.15))
    .cornerRadius(6)
    .padding(.horizontal)
    .padding(.bottom, 8)
  }

  private func installKeyMonitor() {
    if keyMonitor != nil { return }
    keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
      if event.keyCode == 53 {
        if isRecording {
          isRecording = false
        } else {
          MenuBarOpener.toggle()
        }
        return nil
      }

      if isRecording {
        captureHotKey(event)
        return nil
      }

      let mods = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
      guard mods == .command,
            let chars = event.charactersIgnoringModifiers,
            let digit = Int(chars), (1...9).contains(digit),
            digit - 1 < filteredHistory.count
      else { return event }
      PasteSimulator.paste(text: filteredHistory[digit - 1], monitor: monitor)
      return nil
    }
  }

  private func removeKeyMonitor() {
    if let m = keyMonitor {
      NSEvent.removeMonitor(m)
      keyMonitor = nil
    }
  }

  private func captureHotKey(_ event: NSEvent) {
    let mods = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
    let modifierMask: NSEvent.ModifierFlags = [.command, .option, .control, .shift]
    if mods.intersection(modifierMask).isEmpty { return }
    let chars = (event.charactersIgnoringModifiers ?? "?").uppercased()
    HotKeySettings.shared.update(
      HotKeyConfig(
        keyCode: UInt32(event.keyCode),
        carbonModifiers: HotKeyConfig.carbonModifiers(from: mods),
        displayChar: chars
      )
    )
    isRecording = false
  }
}

#Preview {
  ContentView(monitor: ClipboardMonitor())
}
