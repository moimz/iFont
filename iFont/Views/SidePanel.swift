import SwiftUI

/// 본문 오른쪽 설정 칸 (폰트 설정 · 그룹 설정).
/// 맥 26 에서 SwiftUI `.inspector` 는 붙인 뷰가 안전 영역을 잃어 사이드바·툴바 밑으로 파고들 수 있어 쓰지 않고
/// `HStack` + `Divider` 로 직접 그린다 (Ai.md 12번). 경계를 끌어 폭을 바꾼다 (280~400, 앱 전체에 기억)
struct SidePanel<Panel: View>: ViewModifier {
	let isPresented: Bool
	@ViewBuilder let panel: () -> Panel
	@AppStorage("sidePanelWidth") private var width: Double = 320
	/// 끌기 시작할 때의 폭
	@State private var startWidth: Double?

	func body(content: Content) -> some View {
		HStack(spacing: 0) {
			content.frame(maxWidth: .infinity, maxHeight: .infinity)
			if isPresented {
				Divider()
					.overlay {
						// 경계 손잡이: 선보다 넓게 잡히게. 끄는 동안 손잡이도 움직이니 global 좌표로 (Ai.md 12번)
						Color.clear
							.frame(width: 8)
							.contentShape(Rectangle())
							.onHover { inside in if inside { NSCursor.resizeLeftRight.push() } else { NSCursor.pop() } }
							.gesture(DragGesture(minimumDistance: 1, coordinateSpace: .global)
								.onChanged { g in
									let start = startWidth ?? width
									startWidth = start
									width = min(400, max(280, start - g.translation.width))
								}
								.onEnded { _ in startWidth = nil })
					}
				panel()
					.frame(width: width)
					.frame(maxHeight: .infinity)
			}
		}
	}
}

extension View {
	/// 오른쪽 설정 칸 (`.inspector` 대신)
	func sidePanel<P: View>(isPresented: Bool, @ViewBuilder _ panel: @escaping () -> P) -> some View {
		modifier(SidePanel(isPresented: isPresented, panel: panel))
	}
}
