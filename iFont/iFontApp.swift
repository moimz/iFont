import SwiftUI

@main
struct iFontApp: App {
	@State private var store: Store = {
		let s = Store()
		s.load()
		// 자동 업데이트(Sparkle)를 앱이 뜰 때 한 번 만들어 둔다 (하루 한 번 확인)
		_ = Updater.shared
		// 다른 기기에서 iCloud 로 바뀐 파일이 오면 다시 읽는다
		CloudWatcher.shared.start { s.reloadIfChangedOutside() }
		return s
	}()

	var body: some Scene {
		WindowGroup {
			ContentView()
				.environment(store)
				.frame(minWidth: 1000, minHeight: 640)
				.onAppear(perform: debugSetup)
				.onChange(of: store.groups) { store.save() }
				.onChange(of: store.fonts) { store.save() }
				// 앱으로 돌아올 때 앱 밖에서 고친 파일이 있으면 다시 읽는다
				.onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
					store.reloadIfChangedOutside()
				}
		}
		.windowToolbarStyle(.unified)
		.commands {
			// iFont에 관하여: 기본 정보 창 대신 직접 만든 창 (AboutView), 그 아래 업데이트 확인
			CommandGroup(replacing: .appInfo) {
				AboutMenuButton()
				UpdateMenuButton()
			}
			CommandGroup(after: .newItem) {
				// 앱 밖에서 폰트·그룹 파일을 고쳤을 때 다시 읽는다
				Button("모두 다시 읽기") { _ = store.reloadAll() }
					.keyboardShortcut("r")
			}
			CommandGroup(replacing: .importExport) {
				Button("불러오기…") { BackupMenu.importAll(store) }
					.keyboardShortcut("o", modifiers: [.command, .shift])
				Button("내보내기…") { BackupMenu.exportAll(store) }
					.keyboardShortcut("e", modifiers: [.command, .shift])
			}
			// 도움말: 저장소 · 문제 신고 (Ai.md "도움말 메뉴", 도움말 책이 없어 기본 "iFont 도움말" 은 뺀다)
			CommandGroup(replacing: .help) {
				Button("iFont GitHub 페이지") { NSWorkspace.shared.open(URL(string: "https://github.com/moimz/iFont")!) }
				Button("문제 신고…") { NSWorkspace.shared.open(issueURL) }
			}
		}

		// iFont 정보 창
		Window("iFont 정보", id: AboutView.windowID) {
			AboutView()
		}
		.windowResizability(.contentSize)
		.windowStyle(.hiddenTitleBar)
		.restorationBehavior(.disabled)
		.defaultPosition(.center)

		// 앱 설정 (⌘,): 업데이트
		Settings {
			AppSettingsView()
		}
	}

	/// 새 이슈 화면, 본문에 앱 · macOS 버전만 미리 채운다 (개인 정보는 넣지 않는다)
	private var issueURL: URL {
		let os = ProcessInfo.processInfo.operatingSystemVersion
		var c = URLComponents(string: "https://github.com/moimz/iFont/issues/new")!
		c.queryItems = [URLQueryItem(name: "body", value: "\n\n---\niFont \(AppVersion.text) · macOS \(os.majorVersion).\(os.minorVersion).\(os.patchVersion)")]
		return c.url!
	}

	/// 개발용 환경변수
	/// - IFONT_GROUP="그룹이름=경로[|경로…]" : 같은 이름 그룹이 없으면 만들고 SVG·폰트 파일·폴더를 넣는다 (여러 그룹은 ; 로 구분)
	/// - IFONT_IMPORT=config.json 경로 : 같은 이름 폰트가 없으면 Fontello 설정으로 폰트를 가져온다
	private func debugSetup() {
		#if DEBUG
		let env = ProcessInfo.processInfo.environment
		for spec in (env["IFONT_GROUP"] ?? "").split(separator: ";") {
			let parts = spec.split(separator: "=", maxSplits: 1).map(String.init)
			guard parts.count == 2, !store.groups.contains(where: { $0.name == parts[0] }) else { continue }
			var group = store.addGroup()
			group.name = parts[0]
			let result = IconImport.load(parts[1].split(separator: "|").map { URL(fileURLWithPath: String($0)) })
			group.icons = result.icons
			if let i = store.groups.firstIndex(where: { $0.id == group.id }) { store.groups[i] = group }
			print("[iFont] 그룹 \(group.name): \(result.summary)")
		}
		if let path = env["IFONT_IMPORT"] {
			let url = URL(fileURLWithPath: path)
			let name = (try? JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])?["name"] as? String
			if !store.fonts.contains(where: { $0.name == name }), let (_, report) = try? store.importFontello(url) {
				print("[iFont] \(ImportReportText.text(report))")
			}
		}
		#endif
	}
}
