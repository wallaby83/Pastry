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
        List(filteredHistory, id: \.self) { text in
          Button {
            monitor.copyToPasteboard(text)
          } label: {
            Text(text)
              .lineLimit(1)
              .frame(maxWidth: .infinity, alignment: .leading)
          }
          .buttonStyle(.plain)
        }
      }

      Divider()

      VStack(spacing: 8) {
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
  }
}

#Preview {
  ContentView(monitor: ClipboardMonitor())
}
