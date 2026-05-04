import SwiftUI

struct HotKeyRecorder: View {
  @Binding var isRecording: Bool
  private let settings = HotKeySettings.shared

  var body: some View {
    HStack {
      Text("단축키")
        .font(.caption)
        .foregroundStyle(.secondary)
      Spacer()
      Text(isRecording ? "키를 눌러주세요…" : settings.current.displayString)
        .font(.system(.body, design: .monospaced))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(isRecording ? Color.accentColor.opacity(0.2) : Color.gray.opacity(0.15))
        .cornerRadius(4)
      Button(isRecording ? "취소" : "기록") {
        isRecording.toggle()
      }
      .controlSize(.small)
    }
  }
}
