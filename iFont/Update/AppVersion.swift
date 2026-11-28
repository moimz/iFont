import Foundation

/// "2.1 (빌드 7 · cc1f78b)" (Ai.md "앱 안의 버전 표시"). 해시는 빌드 단계 Scripts/stamp-commit.sh 가 Info.plist 의 IFontCommit 에 넣는다
/// ("+" 는 커밋하지 않은 변경이 섞인 빌드). 설정 › 업데이트 "버전" 줄 · 정보 창 · 문제 신고 본문이 같이 쓴다
enum AppVersion {
	static var text: String {
		let info = Bundle.main.infoDictionary
		let v = info?["CFBundleShortVersionString"] as? String ?? "?"
		let b = info?["CFBundleVersion"] as? String ?? "?"
		let c = (info?["IFontCommit"] as? String).map { " · \($0)" } ?? ""
		return "\(v) (빌드 \(b)\(c))"
	}
}
