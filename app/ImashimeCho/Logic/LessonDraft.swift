import Foundation

/// 「戒めを足す」画面で入力中の 1 件。保存できるかの判断と、きっかけの言葉の区切り方を持つ（SwiftData を使わずにテストできる）。
/// 戒めの文は書いた人の言葉のまま使い、言い換えも補いもしない。
struct LessonDraft: Equatable, Sendable {
    /// 何を買った？
    var item = ""
    /// 何が起きた？
    var whatHappened = ""
    /// 次はこうする（1 行、必須）
    var rule = ""
    /// 思い出すきっかけの言葉（区切る前の、入力したままの文字列）
    var triggerText = ""

    /// 「次はこうする」が空のときに出す理由
    static let missingRuleMessage = "「次はこうする」を 1 行入れてください"
    /// きっかけの言葉が 1 つも無いときの注意（保存はできる）
    static let missingTriggerMessage = "きっかけの言葉が無いと「買う前に」では出てきません"
    /// 保存したあとの一言
    static let savedMessage = "入れました。「買う前に」で言葉を入れると出てきます"
    /// きっかけの言葉が無いまま保存したあとの一言
    static let savedWithoutTriggerMessage = "入れました。\(missingTriggerMessage)"

    /// 改行キーが押されて、改行が 1 つだけ入ったか。貼り付けで入った改行や、ふつうの文字は当てはまらない（#25）
    static func isReturnKey(from oldValue: String, to newValue: String) -> Bool {
        func newlines(_ text: String) -> Int { text.filter(\.isNewline).count }
        return newValue.count == oldValue.count + 1 && newlines(newValue) == newlines(oldValue) + 1
    }

    /// 保存する「次はこうする」。改行は空白にして 1 行にする
    var cleanedRule: String {
        rule
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    var canSave: Bool { !cleanedRule.isEmpty }

    /// 保存するきっかけの言葉
    var triggerWords: [String] { Self.splitTriggerWords(triggerText) }

    /// 「、」「,」「，」と改行で区切り、前後の空白を除く。空の言葉は捨てる。
    /// 照合で同じとみなす言葉（大文字小文字・全角半角・空白・ひらがなとカタカナ・語の終わりの「ー」の違い）は、先に書いたほうだけを残す。
    static func splitTriggerWords(_ text: String) -> [String] {
        var seen: Set<String> = []
        return text
            .components(separatedBy: CharacterSet(charactersIn: "、,，").union(.newlines))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { word in
                let key = LessonMatcher.normalize(word)
                return !key.isEmpty && seen.insert(key).inserted
            }
    }

    /// 保存する戒めを作る。「次はこうする」が空なら作らない（nil）
    func makeLesson(createdAt: Date) -> Lesson? {
        guard canSave else { return nil }
        return Lesson(
            item: item.trimmingCharacters(in: .whitespacesAndNewlines),
            whatHappened: whatHappened.trimmingCharacters(in: .whitespacesAndNewlines),
            rule: cleanedRule,
            triggerWords: triggerWords,
            createdAt: createdAt
        )
    }
}

extension LessonDraft {
    /// 保存した戒めを直すときの入力。きっかけの言葉は「、」でつなぎ直す
    init(lesson: Lesson) {
        self.init(
            item: lesson.item,
            whatHappened: lesson.whatHappened,
            rule: lesson.rule,
            triggerText: lesson.triggerWords.joined(separator: "、")
        )
    }

    /// 直した内容を戒めに写す。回数と作った日は変えない。「次はこうする」が空なら何も変えず false を返す
    @discardableResult
    func apply(to lesson: Lesson) -> Bool {
        // 整え方を足すときと同じにするため、いったん戒めを作ってから写す
        guard let edited = makeLesson(createdAt: lesson.createdAt) else { return false }
        lesson.item = edited.item
        lesson.whatHappened = edited.whatHappened
        lesson.rule = edited.rule
        lesson.triggerWords = edited.triggerWords
        return true
    }
}
