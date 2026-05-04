# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 프로젝트 개요

SwiftUI 기반 **macOS 클립보드 히스토리 메뉴바 앱**. Xcode 26.4.1 / Swift 5.0 / macOS deployment target 26.4.
번들 ID: `kr.wallaby.Pastry`. App Sandbox 활성화. Dock 아이콘 없음 (LSUIElement).

## 주요 명령어

```bash
# Xcode로 프로젝트 열기
open Pastry.xcodeproj

# CLI로 빌드
xcodebuild -project Pastry.xcodeproj -scheme Pastry -configuration Debug build

# 클린 빌드
xcodebuild -project Pastry.xcodeproj -scheme Pastry clean
```

테스트 타겟은 아직 없음. 추가하기 전까지 `xcodebuild test`는 동작하지 않음.

## 소스 구성

| 파일 | 역할 |
|---|---|
| `Pastry/PastryApp.swift` | `@main` App. `MenuBarExtra(.window)` Scene + `ClipboardMonitor` 인스턴스 보유. |
| `Pastry/ContentView.swift` | 팝오버 전체 UI. 검색창(`@State` + `TextField`) + 히스토리 리스트(`List`) + 푸터(`Stepper` + 전체삭제·종료 버튼). `@AppStorage("maxHistoryCount")` 로 보관 개수 설정. |
| `Pastry/ClipboardMonitor.swift` | `@Observable final class`. 0.5초 주기 `Timer` 로 `NSPasteboard.changeCount` 폴링, JSON 파일로 영속화, 재복사·중복 제거·`maxCount` 트리밍. |

## 아키텍처 메모

- **MenuBarExtra(.window) 앱**: 일반 `WindowGroup` 대신 `MenuBarExtra` Scene 을 사용. `.menuBarExtraStyle(.window)` 모디파이어로 팝오버 윈도우 스타일을 강제 — 기본 `.menu` 스타일은 NSMenu 흉내라 `List`·`TextField`·`Stepper` 가 제대로 렌더되지 않음.
- **Dock 아이콘 숨김**: `project.pbxproj` 의 Debug/Release 양쪽에 `INFOPLIST_KEY_LSUIElement = YES;` 가 들어있음. 이 프로젝트는 `GENERATE_INFOPLIST_FILE = YES` 라 Info.plist 파일을 직접 두지 않고 `INFOPLIST_KEY_*` 빌드 설정으로 키를 관리한다.
- **PBXFileSystemSynchronizedRootGroup 사용**: `Pastry/` 하위에 `.swift` 파일을 추가하면 `project.pbxproj` 의 sources build phase 를 수정하지 않아도 자동으로 타겟에 포함됨. 새 소스 파일을 만들 때 pbxproj 를 건드릴 필요 없음.
- **Swift 동시성 기본값**: `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`. 별도 지정이 없는 타입/함수는 MainActor 에 격리됨 — 백그라운드 작업은 명시적으로 `nonisolated`/`Task.detached` 로 분리해야 함.
- **Observation 프레임워크**: `ClipboardMonitor` 는 `@Observable` 매크로(macOS 14+/Swift 5.9+) 를 사용. `ContentView` 가 `monitor.history` 를 읽으면 SwiftUI 가 자동으로 의존성을 등록하고, 변경 시 해당 view 만 재렌더링한다. `@StateObject`/`ObservableObject` 패턴은 사용하지 않음.
- **영속화 경로**: `URL.applicationSupportDirectory.appendingPathComponent("clipboard_history.json")`. App Sandbox 환경에선 `~/Library/Containers/kr.wallaby.Pastry/Data/Library/Application Support/clipboard_history.json` 으로 리디렉션됨. JSON 은 `[String]` 직배열 형식.
- **설정 키**: `UserDefaults` 의 `"maxHistoryCount"` 키 하나. `ContentView` 는 `@AppStorage` 로, `ClipboardMonitor` 는 `UserDefaults.standard.integer(forKey:)` 로 같은 키를 참조한다 (값 없으면 50 기본).
