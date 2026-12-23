import Foundation
import SwiftData
import Testing
@testable import ImashimeCho

private let tokyo = TimeZone(identifier: "Asia/Tokyo")!

private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = tokyo
    return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
}

struct LessonBookTests {
    @Test func いつ何を買ったかを年月と名前で出す() {
        #expect(LessonBook.whenAndItem(createdAt: at(2026, 5, 3), item: "大きいスタンドマイク", timeZone: tokyo) == "2026-05・大きいスタンドマイク")
        #expect(LessonBook.whenAndItem(createdAt: at(2026, 11, 3), item: "", timeZone: tokyo) == "2026-11")
    }

    @Test func 年末と元日は端末の時間帯の年月になる() {
        #expect(LessonBook.whenAndItem(createdAt: at(2026, 12, 31, 23), item: "", timeZone: tokyo) == "2026-12")
        #expect(LessonBook.whenAndItem(createdAt: at(2027, 1, 1, 0), item: "", timeZone: tokyo) == "2027-01")
    }

    @Test func 件数の見出し() {
        #expect(LessonBook.countText(3) == "戒め 3 件")
    }

    @Test func 読み上げは戒めと回数ときっかけの言葉を続けて読む() {
        #expect(
            LessonBook.accessibilityLabel(rule: "有線を選ぶ", whenAndItem: "2026-11・マイク", kept: 2, broke: 1, triggerWords: ["マイク", "配信"])
                == "有線を選ぶ。2026-11・マイク。守れた 2 回、またやった 1 回。きっかけの言葉、マイク、配信"
        )
        #expect(
            LessonBook.accessibilityLabel(rule: "有線を選ぶ", whenAndItem: "2026-11", kept: 0, broke: 0, triggerWords: [])
                == "有線を選ぶ。2026-11。守れた 0 回、またやった 0 回。きっかけの言葉はありません"
        )
    }
}

struct FreeLessonLimitTests {
    @Test func 無料は10件まで数える() {
        #expect(FreeLessonLimit.maxLessons == 10)
        #expect(FreeLessonLimit.remaining(count: 0) == 10)
        #expect(FreeLessonLimit.remaining(count: 9) == 1)
        #expect(!FreeLessonLimit.isReached(count: 9))
        #expect(FreeLessonLimit.isReached(count: 10))
    }

    @Test func 超えても残りはマイナスにならない() {
        #expect(FreeLessonLimit.remaining(count: 12) == 0)
        #expect(FreeLessonLimit.isReached(count: 12))
    }
}

struct LessonEditTests {
    private func makeLesson() -> Lesson {
        Lesson(
            item: "ピンマイク",
            whatHappened: "声がこもった",
            rule: "マイクとしては買わない",
            triggerWords: ["マイク", "Bluetooth"],
            keptCount: 2,
            brokeCount: 1,
            createdAt: at(2026, 11, 3)
        )
    }

    @Test func 開くと保存した言葉が入力欄に入り_そのまま保存しても変わらない() {
        let lesson = makeLesson()
        let draft = LessonDraft(lesson: lesson)
        #expect(draft == LessonDraft(item: "ピンマイク", whatHappened: "声がこもった", rule: "マイクとしては買わない", triggerText: "マイク、Bluetooth"))
        #expect(draft.apply(to: lesson))
        #expect(LessonDraft(lesson: lesson) == draft)
    }

    @Test func 直すと言葉だけが変わり_回数と作った日は変わらない() {
        let lesson = makeLesson()
        var draft = LessonDraft(lesson: lesson)
        draft.rule = " 有線を選ぶ "
        draft.triggerText = "マイク、配信、マイク"
        #expect(draft.apply(to: lesson))
        #expect(lesson.rule == "有線を選ぶ")
        #expect(lesson.triggerWords == ["マイク", "配信"])
        #expect(lesson.keptCount == 2)
        #expect(lesson.brokeCount == 1)
        #expect(lesson.createdAt == at(2026, 11, 3))
    }

    @Test func 次はこうするを空にしたら何も変えない() {
        let lesson = makeLesson()
        var draft = LessonDraft(lesson: lesson)
        draft.item = "別の物"
        draft.rule = " "
        #expect(!draft.apply(to: lesson))
        #expect(lesson.item == "ピンマイク")
        #expect(lesson.rule == "マイクとしては買わない")
    }
}

@MainActor
struct LessonEditWithSwiftDataTests {
    @Test func 直したきっかけの言葉がすぐ照合に使われ_増えた件は作られない() throws {
        let container = try ModelContainer(for: Lesson.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let lesson = Lesson(item: "マイク", whatHappened: "", rule: "有線を選ぶ", triggerWords: ["マイク"])
        context.insert(lesson)
        try context.save()

        var draft = LessonDraft(lesson: lesson)
        draft.triggerText = "イヤホン"
        #expect(draft.apply(to: lesson))
        try context.save()

        let lessons = try context.fetch(FetchDescriptor<Lesson>())
        #expect(lessons.count == 1)
        #expect(LessonMatcher.matching("ワイヤレスイヤホン", in: lessons).count == 1)
        #expect(LessonMatcher.matching("ピンマイク", in: lessons).isEmpty)
    }
}
