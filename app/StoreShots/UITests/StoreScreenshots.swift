import XCTest

/// ストア用の 4 枚を、本物の画面を人と同じ順に押して撮る。見本は `ShotsApp` が入れる。
final class StoreScreenshots: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testBeforeBuying() {
        launch()
        write("配信用のマイク", into: "例: ワイヤレスイヤホン")
        expectText("label CONTAINS '前の自分から 2 件'")
        shoot("1-before-buying")
    }

    @MainActor
    func testAdd() {
        launch()
        openTab("戒めを足す")
        write("折りたたみの机", into: "何を買った？")
        write("広げる場所がなく、使わなかった", into: "何が起きた？")
        write("広げたときの大きさを、床で確かめる", into: "次はこうする（1 行）")
        write("机、家具、折りたたみ", into: "思い出すきっかけの言葉（、で区切る）")
        shoot("2-add")
    }

    @MainActor
    func testBook() {
        launch()
        openTab("戒め帳")
        expectText("label == '戒め 4 件'")
        shoot("3-book")
    }

    @MainActor
    func testRelated() {
        launch()
        write("冬の上着", into: "例: ワイヤレスイヤホン")
        expectText("label CONTAINS '前の自分から 1 件'")
        shoot("4-related")
    }


    @MainActor
    private func launch(_ extra: [String] = []) {
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"] + extra
        app.launch()
    }

    /// 下のタブ（iPad では上に出る）を押す
    @MainActor
    private func openTab(_ title: String) {
        let inBar = app.tabBars.buttons[title].firstMatch
        if inBar.waitForExistence(timeout: 60) { inBar.tap() } else { tapButton("label == '\(title)'") }
    }

    @MainActor
    private func tapButton(_ predicate: String) {
        let button = app.buttons.matching(NSPredicate(format: predicate)).firstMatch
        guard button.waitForExistence(timeout: 10) else { return fail("ボタンが無い: \(predicate)") }
        button.tap()
    }

    /// 欄に書く。`label` は欄の読み上げ名か、薄い字の例
    @MainActor
    private func write(_ text: String, into label: String) {
        let match = NSPredicate(format: "label == %@ OR placeholderValue == %@", label, label)
        let field = app.descendants(matching: .any)
            .matching(NSCompoundPredicate(andPredicateWithSubpredicates: [match, NSPredicate(format: "elementType IN {49, 52}")])).firstMatch
        guard field.waitForExistence(timeout: 10) else { return fail("欄が無い: \(label)") }
        // 前の欄のキーボードが閉じるのと重なると字が入らないことがあるので、入ったかを見て、空なら書き直す
        for _ in 1...3 {
            field.tap()
            field.typeText(text)
            if field.value as? String == text { return }
            if field.value as? String != label, let value = field.value as? String, !value.hasPrefix("例: ") { break }
        }
        fail("書けない: \(label) / 欄: \(String(describing: field.value))")
    }

    @MainActor
    private func shoot(_ name: String) {
        // キーボードが閉じて、画面の切り替わりが終わるのを待つ
        for _ in 0..<15 where app.keyboards.count > 0 { Thread.sleep(forTimeInterval: 1) }
        Thread.sleep(forTimeInterval: 2)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    /// 止まったときの画面と、出ている部品の名前を残す
    @MainActor
    private func fail(_ message: String) {
        shoot("failure")
        let labels = (app.buttons.allElementsBoundByIndex + app.staticTexts.allElementsBoundByIndex).map(\.label)
        XCTFail("\(message) / 画面: \(labels)")
    }

    @MainActor
    private func expectText(_ predicate: String) {
        let text = app.descendants(matching: .any).matching(NSPredicate(format: predicate)).firstMatch
        if !text.waitForExistence(timeout: 10) { fail("文字が無い: \(predicate)") }
    }
}
