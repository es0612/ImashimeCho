import Foundation
import SwiftData
import Testing
@testable import ImashimeCho

/// 「守れた」を数えるテスト用（SwiftData を使わない）
private final class StubLesson: KeptCountable, LessonMatchable {
    let triggerWords: [String]
    var keptCount: Int

    init(triggerWords: [String], keptCount: Int = 0) {
        self.triggerWords = triggerWords
        self.keptCount = keptCount
    }
}

struct BeforeBuyingLogicTests {
    @Test func やめると表示中の戒めの守れたがそれぞれ1増える() {
        let a = StubLesson(triggerWords: ["マイク"], keptCount: 2)
        let b = StubLesson(triggerWords: ["bluetooth"])
        BeforeBuyingLogic.apply(.stop, to: [a, b])
        #expect(a.keptCount == 3)
        #expect(b.keptCount == 1)
    }

    @Test func 寝かせても表示中の戒めの守れたがそれぞれ1増える() {
        let a = StubLesson(triggerWords: ["マイク"])
        BeforeBuyingLogic.apply(.wait, to: [a])
        #expect(a.keptCount == 1)
    }

    @Test func それでも買うは守れたを変えない() {
        let a = StubLesson(triggerWords: ["マイク"], keptCount: 2)
        BeforeBuyingLogic.apply(.buyAnyway, to: [a])
        #expect(a.keptCount == 2)
    }

    @Test func 表示していない戒めは数えない() {
        let mic = StubLesson(triggerWords: ["マイク"])
        let chair = StubLesson(triggerWords: ["ゲーミングチェア"])
        let shown = LessonMatcher.matching("スタンドマイク", in: [mic, chair])
        BeforeBuyingLogic.apply(.stop, to: shown)
        #expect(mic.keptCount == 1)
        #expect(chair.keptCount == 0)
    }

    @Test func 買う物を入れるまでは選ばせない() {
        #expect(!BeforeBuyingLogic.canDecide(input: ""))
        #expect(!BeforeBuyingLogic.canDecide(input: " \n"))
        #expect(BeforeBuyingLogic.canDecide(input: "マイク"))
    }

    @Test func 合った件数の見出しと_合わないときの一言() {
        #expect(BeforeBuyingLogic.matchSummary(count: 2) == "前の自分から 2 件")
        #expect(BeforeBuyingLogic.noMatchMessage == "この物に関係する戒めは、まだありません")
    }

    @Test func 戒めが0件なら_入力に関係なく足す案内を出す() {
        #expect(BeforeBuyingLogic.guidance(lessonCount: 0, input: "", shownCount: 0) == .addFirstLesson)
        #expect(BeforeBuyingLogic.guidance(lessonCount: 0, input: "マイク", shownCount: 0) == .addFirstLesson)
    }

    @Test func 戒めがあれば_入力と合った件数で出し分ける() {
        #expect(BeforeBuyingLogic.guidance(lessonCount: 1, input: " \u{3000}\n", shownCount: 0) == .nothing)
        #expect(BeforeBuyingLogic.guidance(lessonCount: 1, input: "椅子", shownCount: 0) == .noMatch)
        #expect(BeforeBuyingLogic.guidance(lessonCount: 3, input: "マイク", shownCount: 2) == .matches)
    }

    @Test func 押したことが分かる一言を出す() {
        #expect(BeforeBuyingLogic.message(for: .stop, shownCount: 2) == "やめました。戒め 2 件の「守れた」が増えました")
        #expect(BeforeBuyingLogic.message(for: .stop, shownCount: 0) == "やめました")
        #expect(BeforeBuyingLogic.message(for: .wait, shownCount: 1) == "寝かせました。戒め 1 件の「守れた」が増えました")
        #expect(BeforeBuyingLogic.message(for: .buyAnyway, shownCount: 3) == "「それでも買う」を受け取りました")
    }

    @Test func やめる寝かせるの後は入力を空にし_それでも買うは残す() {
        #expect(BeforeBuyingLogic.clearsInput(after: .stop))
        #expect(BeforeBuyingLogic.clearsInput(after: .wait))
        #expect(!BeforeBuyingLogic.clearsInput(after: .buyAnyway))
    }
}

struct AppTabTests {
    @Test func 起動は買う前にで_タブは試作と同じ並び() {
        #expect(AppTab.initial == .beforeBuying)
        #expect(AppTab.allCases.map(\.title) == ["買う前に", "戒めを足す", "戒め帳"])
    }
}

/// 「次はこうする」だけの戒めでも、区切りの記号だけの行を出さない（#14）
struct LessonHitTextTests {
    @Test func カードの2行目は_空の部分を区切りごと省く() {
        #expect(BeforeBuyingLogic.detailText(item: "マイク", whatHappened: "音が悪い") == "マイク：音が悪い")
        #expect(BeforeBuyingLogic.detailText(item: "マイク", whatHappened: "") == "マイク")
        #expect(BeforeBuyingLogic.detailText(item: "", whatHappened: "音が悪い") == "音が悪い")
        #expect(BeforeBuyingLogic.detailText(item: "", whatHappened: "") == nil)
    }

    @Test func 読み上げも_空の部分を省く() {
        func label(_ item: String, _ whatHappened: String) -> String {
            BeforeBuyingLogic.hitAccessibilityLabel(rule: "有線を選ぶ", item: item, whatHappened: whatHappened, kept: 2)
        }
        #expect(label("マイク", "音が悪い") == "前にやった。有線を選ぶ。マイク、音が悪い。守れた 2 回")
        #expect(label("マイク", "") == "前にやった。有線を選ぶ。マイク。守れた 2 回")
        #expect(label("", "音が悪い") == "前にやった。有線を選ぶ。音が悪い。守れた 2 回")
        #expect(label("", "") == "前にやった。有線を選ぶ。守れた 2 回")
    }
}

@MainActor
struct BeforeBuyingWithSwiftDataTests {
    @Test func 最初の1件を足すと_案内が消えてすぐ照合に出る() throws {
        let container = try ModelContainer(for: Lesson.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext

        func guidance(for input: String) throws -> BeforeBuyingGuidance {
            let lessons = try context.fetch(FetchDescriptor<Lesson>())
            let shown = LessonMatcher.matching(input, in: lessons)
            return BeforeBuyingLogic.guidance(lessonCount: lessons.count, input: input, shownCount: shown.count)
        }
        #expect(try guidance(for: "ピンマイク") == .addFirstLesson)

        let lesson = try #require(LessonDraft(rule: "有線を選ぶ", triggerText: "マイク").makeLesson(createdAt: .now))
        context.insert(lesson)
        try context.save()

        #expect(try guidance(for: "ピンマイク") == .matches)
        #expect(try guidance(for: "椅子") == .noMatch)
    }

    @Test func 保存した戒めでも照合して守れたが増える() throws {
        let container = try ModelContainer(for: Lesson.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let mic = Lesson(item: "ピンマイク", whatHappened: "声がこもった", rule: "マイクとしては買わない", triggerWords: ["マイク"])
        let chair = Lesson(item: "椅子", whatHappened: "腰が痛い", rule: "座ってから買う", triggerWords: ["チェア"])
        context.insert(mic)
        context.insert(chair)
        try context.save()

        let lessons = try context.fetch(FetchDescriptor<Lesson>())
        let shown = LessonMatcher.matching("Bluetooth のピンマイク", in: lessons)
        BeforeBuyingLogic.apply(.wait, to: shown)
        try context.save()

        #expect(shown.count == 1)
        #expect(mic.keptCount == 1)
        #expect(chair.keptCount == 0)
    }
}
