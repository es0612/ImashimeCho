import CoreGraphics

/// 「戒めを足す」で、キーボードが出ている間にどこまで動かすかを決める（#29）。
/// 位置はどれも、スクロールする中身の上端から測る。
enum AddLessonScroll {
    enum Target: Equatable, Sendable {
        /// 「戒め帳に入れる」が見える所まで動かす。書いている欄も画面に残る
        case saveButton
        /// 欄とボタンの両方は入らないので、書いている欄を画面の上端に寄せる
        case field
    }

    /// ボタンの下と、キーボードの間にあける幅
    static let saveButtonMargin: CGFloat = 12

    /// 動かす先。書いている欄だけで画面からはみ出すときは nil（文字を打っている行を隠さないよう、動かさない）
    static func target(field: ClosedRange<CGFloat>, saveButtonBottom: CGFloat, visibleHeight: CGFloat) -> Target? {
        if saveButtonBottom + saveButtonMargin - field.lowerBound <= visibleHeight { return .saveButton }
        if field.upperBound - field.lowerBound <= visibleHeight { return .field }
        return nil
    }
}
