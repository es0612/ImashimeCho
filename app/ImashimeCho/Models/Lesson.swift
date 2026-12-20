import Foundation
import SwiftData

/// 戒め 1 件。失敗した買い物から作った「次はこうする」の 1 行と、それを思い出すきっかけの言葉を持つ。
@Model
final class Lesson {
    /// 何を買ったか（例「Bluetooth のピンマイク」）
    var item: String
    /// 何が起きたか（例「音が遅れて配信に使えなかった」）
    var whatHappened: String
    /// 次はこうする（1 行。必須なので省略できない形にしている）
    var rule: String
    /// 思い出すきっかけの言葉（例 ["マイク", "Bluetooth"]）
    var triggerWords: [String]
    /// 買う前に出て、やめた・寝かせた回数
    var keptCount: Int
    /// 出ていたのに、また同じ失敗をした回数
    var brokeCount: Int
    /// 作った日
    var createdAt: Date

    init(
        item: String,
        whatHappened: String,
        rule: String,
        triggerWords: [String],
        keptCount: Int = 0,
        brokeCount: Int = 0,
        createdAt: Date = .now
    ) {
        self.item = item
        self.whatHappened = whatHappened
        self.rule = rule
        self.triggerWords = triggerWords
        self.keptCount = keptCount
        self.brokeCount = brokeCount
        self.createdAt = createdAt
    }
}

extension Lesson: LessonMatchable {}
