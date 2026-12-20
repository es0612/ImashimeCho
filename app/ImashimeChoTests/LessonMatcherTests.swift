import Foundation
import Testing
@testable import ImashimeCho

/// 照合のテスト用。SwiftData を使わずに、きっかけの言葉だけを持たせる。
private struct StubLesson: LessonMatchable, Equatable {
    let name: String
    let triggerWords: [String]
}

struct LessonMatcherTests {
    private let mic = StubLesson(name: "マイク", triggerWords: ["マイク", "Bluetooth", "配信"])
    private let earphone = StubLesson(name: "イヤホン", triggerWords: ["イヤホン", "ノイキャン"])
    private let chair = StubLesson(name: "椅子", triggerWords: ["ゲーミングチェア"])

    private var all: [StubLesson] { [mic, earphone, chair] }

    @Test func きっかけの言葉が入力に部分一致すれば合う() {
        #expect(LessonMatcher.matching("Bluetooth のピンマイク", in: all) == [mic])
    }

    @Test func 大文字小文字の違いは同じとみなす() {
        #expect(LessonMatcher.matching("BLUETOOTH スピーカー", in: all) == [mic])
        #expect(LessonMatcher.matching("bluetooth", in: all) == [mic])
    }

    @Test func 全角の英字は半角と同じとみなす() {
        #expect(LessonMatcher.matching("ＢＬＵＥＴＯＯＴＨ", in: all) == [mic])
        #expect(LessonMatcher.matching("ｂｌｕｅｔｏｏｔｈ", in: all) == [mic])
    }

    @Test func 半角カナは全角カナと同じとみなす() {
        #expect(LessonMatcher.matching("ﾜｲﾔﾚｽﾏｲｸ", in: all) == [mic])
        // 濁点つきの半角カナ（2 文字）も 1 文字の全角カナにそろう
        #expect(LessonMatcher.matching("ｹﾞｰﾐﾝｸﾞﾁｪｱ", in: all) == [chair])
    }

    @Test func 空白の違いは同じとみなす() {
        // 入力の側の空白（半角・全角）
        #expect(LessonMatcher.matching("ゲーミング チェア", in: all) == [chair])
        #expect(LessonMatcher.matching("ゲーミング\u{3000}チェア", in: all) == [chair])
        // きっかけの言葉の側の空白
        let spaced = StubLesson(name: "空白入り", triggerWords: [" ノイズ キャンセル "])
        #expect(LessonMatcher.matching("ノイズキャンセルのヘッドホン", in: [spaced]) == [spaced])
    }

    @Test func 合う戒めだけを渡された順のまま返す() {
        let input = "ノイキャンのBluetoothイヤホン"
        #expect(LessonMatcher.matching(input, in: all) == [mic, earphone])
        #expect(LessonMatcher.matching(input, in: [earphone, chair, mic]) == [earphone, mic])
    }

    @Test func 合わない入力では空を返す() {
        #expect(LessonMatcher.matching("電動歯ブラシ", in: all).isEmpty)
    }

    @Test func 空の入力では空を返す() {
        #expect(LessonMatcher.matching("", in: all).isEmpty)
        #expect(LessonMatcher.matching("  \u{3000}\n", in: all).isEmpty)
    }

    @Test func 戒めが無ければ空を返す() {
        #expect(LessonMatcher.matching("マイク", in: [StubLesson]()).isEmpty)
    }

    @Test func 空のきっかけの言葉は何にも合わない() {
        // 空の言葉は文字列としてはどの入力にも含まれるので、除いておかないと全部に合ってしまう
        let blank = StubLesson(name: "空", triggerWords: ["", " ", "\u{3000}"])
        #expect(LessonMatcher.matching("電動歯ブラシ", in: [blank]).isEmpty)
    }

    @Test func 戒めのモデルでも照合できる() {
        let lesson = Lesson(
            item: "Bluetooth のピンマイク",
            whatHappened: "音が遅れて配信に使えなかった",
            rule: "配信に使うマイクは有線を選ぶ",
            triggerWords: ["マイク", "Bluetooth"]
        )
        let matched = LessonMatcher.matching("ワイヤレスマイク", in: [lesson])
        #expect(matched.count == 1)
        #expect(matched.first?.rule == "配信に使うマイクは有線を選ぶ")
    }

    @Test func 戒めのモデルは回数を0から始める() {
        let created = Date(timeIntervalSince1970: 1_766_000_000)
        let lesson = Lesson(item: "イヤホン", whatHappened: "耳が痛い", rule: "店で試着してから買う", triggerWords: ["イヤホン"], createdAt: created)
        #expect(lesson.keptCount == 0)
        #expect(lesson.brokeCount == 0)
        #expect(lesson.createdAt == created)
    }
}
