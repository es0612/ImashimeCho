import CoreGraphics
import Testing
@testable import ImashimeCho

/// 「戒めを足す」で、キーボードを出したまま「戒め帳に入れる」を押せる所まで動かす（#29）
@Suite("戒めを足す：キーボードが出ている間に動かす先")
struct AddLessonScrollTests {
    /// 高さ 66 の欄が 80 おきに 4 つ、その下に高さ 48 のボタンが並ぶ画面（上の余白は 12）
    private static let fields: [ClosedRange<CGFloat>] = [12...78, 92...158, 172...238, 252...318]
    private static let saveButtonBottom: CGFloat = 380

    private func target(_ index: Int, visibleHeight: CGFloat) -> AddLessonScroll.Target? {
        AddLessonScroll.target(
            field: Self.fields[index],
            saveButtonBottom: Self.saveButtonBottom,
            visibleHeight: visibleHeight
        )
    }

    @Test("高さが足りれば、どの欄に書いていてもボタンまで動かす", arguments: 0..<4)
    func showsSaveButton(index: Int) {
        #expect(target(index, visibleHeight: 400) == .saveButton)
    }

    @Test("ボタンまで入らない欄では、書いている欄を優先する")
    func prefersFieldOnSmallScreen() {
        #expect(target(0, visibleHeight: 340) == .field)
        #expect(target(1, visibleHeight: 340) == .saveButton)
        #expect(target(2, visibleHeight: 340) == .saveButton)
        #expect(target(3, visibleHeight: 340) == .saveButton)
    }

    @Test("ボタンの下のすき間まで、ちょうど入る高さが境目")
    func boundary() {
        // 欄の上端 92 から、ボタンの下端 380 + すき間 12 まで
        #expect(target(1, visibleHeight: 300) == .saveButton)
        #expect(target(1, visibleHeight: 299) == .field)
    }

    @Test("長い文で欄だけでも入りきらないときは、動かさない")
    func leavesTallField() {
        #expect(AddLessonScroll.target(field: 12...400, saveButtonBottom: 700, visibleHeight: 340) == nil)
        #expect(AddLessonScroll.target(field: 12...352, saveButtonBottom: 700, visibleHeight: 340) == .field)
    }
}
