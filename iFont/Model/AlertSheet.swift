import AppKit

/// 알림 창을 띄운다: 앱 창이 있으면 그 창의 시트로, 없으면 따로 된 창(runModal)으로 (Ai.md 12번 "확인 창 모양", iSQL Views/Confirm.swift 와 같은 원칙).
/// runModal 은 앱 전체를 멈추는 따로 된 창이라 창이 있을 때는 쓰지 않는다
@MainActor
enum AlertSheet {
	static func show(_ alert: NSAlert, then done: ((NSApplication.ModalResponse) -> Void)? = nil) {
		// 한국어 "취소" 버튼은 Esc 가 저절로 붙지 않는다
		for b in alert.buttons where b.title == "취소" { b.keyEquivalent = "\u{1b}" }
		if let window = NSApp.keyWindow ?? NSApp.mainWindow, window.attachedSheet == nil {
			alert.beginSheetModal(for: window) { done?($0) }
		} else {
			done?(alert.runModal())
		}
	}
}
