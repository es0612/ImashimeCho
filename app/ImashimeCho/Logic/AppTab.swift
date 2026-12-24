/// 下のタブで行き来する 3 画面。並びは試作（docs/prototype.html）と同じ
enum AppTab: Hashable, CaseIterable, Sendable {
    case beforeBuying
    case addLesson
    case lessonBook

    /// 起動したときに開く画面。買う直前にすぐ使えるように「買う前に」にする
    static let initial = AppTab.beforeBuying

    var title: String {
        switch self {
        case .beforeBuying: "買う前に"
        case .addLesson: "戒めを足す"
        case .lessonBook: "戒め帳"
        }
    }

    var systemImage: String {
        switch self {
        case .beforeBuying: "cart"
        case .addLesson: "square.and.pencil"
        case .lessonBook: "book.closed"
        }
    }
}
