import Foundation

/// 「戒め帳」画面の並べ方と表示の文（SwiftData を使わずにテストできる）
enum LessonBook {
    /// 戒めが 1 件も無いときの一言
    static let emptyMessage = "戒めはまだありません。買い物で失敗したら「戒めを足す」から 1 行どうぞ"

    /// 件数の見出し（例「戒め 3 件」）
    static func countText(_ count: Int) -> String {
        "戒め \(count) 件"
    }

    /// いつ／何を買ったか（例「2026-11・大きいスタンドマイク」）。物の名前が無ければ年月だけ
    static func whenAndItem(createdAt: Date, item: String, timeZone: TimeZone = .current) -> String {
        // 端末の暦が和暦でも西暦で出す
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month], from: createdAt)
        let month = parts.month ?? 0
        let yearMonth = "\(parts.year ?? 0)-\(month < 10 ? "0" : "")\(month)"
        return item.isEmpty ? yearMonth : "\(yearMonth)・\(item)"
    }

    /// VoiceOver の読み上げ（例「有線を選ぶ。2026-11・マイク。守れた 2 回、またやった 1 回。きっかけの言葉、マイク、配信」）
    static func accessibilityLabel(rule: String, whenAndItem: String, kept: Int, broke: Int, triggerWords: [String]) -> String {
        let words = triggerWords.isEmpty ? "きっかけの言葉はありません" : "きっかけの言葉、\(triggerWords.joined(separator: "、"))"
        return "\(rule)。\(whenAndItem)。守れた \(kept) 回、またやった \(broke) 回。\(words)"
    }
}

/// 無料で持てる戒めの数。今は数えるだけで、超えても止めない（課金はまだ入れない。#4）
enum FreeLessonLimit {
    static let maxLessons = 10

    /// 無料であと何件足せるか（超えていたら 0）
    static func remaining(count: Int) -> Int {
        max(maxLessons - count, 0)
    }

    /// 無料の上限に達しているか
    static func isReached(count: Int) -> Bool {
        count >= maxLessons
    }
}
