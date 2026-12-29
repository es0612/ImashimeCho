import Foundation
import SwiftData
import Testing
@testable import ImashimeCho

struct TriggerWordSplitTests {
    @Test func 読点とカンマで区切る() {
        #expect(LessonDraft.splitTriggerWords("マイク、Bluetooth,配信，机") == ["マイク", "Bluetooth", "配信", "机"])
    }

    @Test func 改行でも区切る() {
        #expect(LessonDraft.splitTriggerWords("マイク\n配信") == ["マイク", "配信"])
    }

    @Test func 前後の空白は除き_言葉の中の空白は残す() {
        #expect(LessonDraft.splitTriggerWords(" マイク 、\u{3000}ノイズ キャンセル\u{3000}") == ["マイク", "ノイズ キャンセル"])
    }

    @Test func 空の言葉は捨てる() {
        #expect(LessonDraft.splitTriggerWords("、マイク、、 、\u{3000},") == ["マイク"])
        #expect(LessonDraft.splitTriggerWords("").isEmpty)
        #expect(LessonDraft.splitTriggerWords(" 、 ").isEmpty)
    }

    @Test func 照合で同じになる言葉は先に書いたほうだけ残す() {
        #expect(LessonDraft.splitTriggerWords("Bluetooth、bluetooth、ＢＬＵＥＴＯＯＴＨ、マイク") == ["Bluetooth", "マイク"])
        // ひらがなとカタカナ、語の終わりの「ー」の違いも、照合と同じく 1 つにまとめる（#11）
        #expect(LessonDraft.splitTriggerWords("スピーカー、すぴーか、スピーカ、イヤホン") == ["スピーカー", "イヤホン"])
    }
}

struct LessonDraftTests {
    @Test func 次はこうするが空なら保存できない() {
        var draft = LessonDraft(item: "マイク", whatHappened: "音が悪い", rule: "", triggerText: "マイク")
        #expect(!draft.canSave)
        #expect(draft.makeLesson(createdAt: .now) == nil)

        draft.rule = " \u{3000}\n"
        #expect(!draft.canSave)
        #expect(draft.makeLesson(createdAt: .now) == nil)
    }

    @Test func 次はこうするだけでも保存できる() {
        let lesson = LessonDraft(rule: "店で試してから買う").makeLesson(createdAt: .now)
        #expect(lesson?.rule == "店で試してから買う")
        #expect(lesson?.triggerWords.isEmpty == true)
    }

    @Test func 書いた言葉のまま_前後の空白だけ除いて戒めにする() {
        let created = Date(timeIntervalSince1970: 1_766_000_000)
        let lesson = LessonDraft(
            item: " 首かけのマイク ",
            whatHappened: "音が悪いと言われた\n",
            rule: " マイクは有線を選ぶ ",
            triggerText: "マイク、配信"
        ).makeLesson(createdAt: created)
        #expect(lesson?.item == "首かけのマイク")
        #expect(lesson?.whatHappened == "音が悪いと言われた")
        #expect(lesson?.rule == "マイクは有線を選ぶ")
        #expect(lesson?.triggerWords == ["マイク", "配信"])
        #expect(lesson?.keptCount == 0)
        #expect(lesson?.brokeCount == 0)
        #expect(lesson?.createdAt == created)
    }

    @Test func 次はこうするの改行は1行にまとめる() {
        #expect(LessonDraft(rule: "マイクは\n 有線を選ぶ\n").cleanedRule == "マイクは 有線を選ぶ")
    }

    @Test func 改行キーで入った改行だけを見分ける() {
        #expect(LessonDraft.isReturnKey(from: "マイク", to: "マイク\n"))
        #expect(LessonDraft.isReturnKey(from: "", to: "\n"))
        #expect(LessonDraft.isReturnKey(from: "有線を選ぶ", to: "有線\nを選ぶ")) // 途中で押したとき
        #expect(LessonDraft.isReturnKey(from: "1 行目\n2 行目", to: "1 行目\n2 行目\n")) // 前からある改行は残す
        #expect(!LessonDraft.isReturnKey(from: "マイク", to: "マイクは"))
        #expect(!LessonDraft.isReturnKey(from: "マイク\n", to: "マイク"))
        #expect(!LessonDraft.isReturnKey(from: "", to: "1 行目\n2 行目")) // 貼り付け
    }
}

@MainActor
struct AddLessonWithSwiftDataTests {
    @Test func 保存した戒めがすぐ買う前にの照合に使われる() throws {
        let container = try ModelContainer(for: Lesson.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let lesson = try #require(
            LessonDraft(rule: "マイクは有線を選ぶ", triggerText: "マイク、Bluetooth").makeLesson(createdAt: .now)
        )
        context.insert(lesson)
        try context.save()

        let lessons = try context.fetch(FetchDescriptor<Lesson>())
        #expect(LessonMatcher.matching("ｂｌｕｅｔｏｏｔｈ のイヤホン", in: lessons).map(\.rule) == ["マイクは有線を選ぶ"])
        #expect(LessonMatcher.matching("電動歯ブラシ", in: lessons).isEmpty)
    }
}
