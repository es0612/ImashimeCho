import Foundation

/// 「買う前に」で選べること
enum BeforeBuyingDecision: Equatable, Sendable {
    /// やめる
    case stop
    /// 寝かせる（あとでもう一度考える）
    case wait
    /// それでも買う（今回は押したことの表示だけ。1 か月後の振り返りは 2 版目）
    case buyAnyway
}

/// 「買う前に」の入力欄の下に出すもの
enum BeforeBuyingGuidance: Equatable, Sendable {
    /// 戒めがまだ 1 件も無い。「戒めを足す」へ案内する
    case addFirstLesson
    /// まだ何も入れていない。何も出さない
    case nothing
    /// 合う戒めが無い
    case noMatch
    /// 合う戒めを並べる
    case matches
}

/// 「守れた」の数を増やせる戒め（SwiftData を使わずにテストできるようにプロトコルにしている）
protocol KeptCountable: AnyObject {
    var keptCount: Int { get set }
}

/// 「買う前に」画面の表示と、選んだときの数え方。
enum BeforeBuyingLogic {
    /// 合う戒めが無いときの一言
    static let noMatchMessage = "この物に関係する戒めは、まだありません"

    /// 戒めが 1 件も無いときの案内
    static let firstLessonMessage = "まだ戒めがありません。前に失敗した買い物を 1 つ足しておくと、似た物を買う前にここに出ます"

    /// 入力欄の下に何を出すか。戒めが 0 件なら、何を入れても合わないので、入力に関係なく案内を出す
    static func guidance(lessonCount: Int, input: String, shownCount: Int) -> BeforeBuyingGuidance {
        if lessonCount == 0 { return .addFirstLesson }
        if input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return .nothing }
        return shownCount == 0 ? .noMatch : .matches
    }

    /// 合った件数の見出し（例「前の自分から 2 件」）
    static func matchSummary(count: Int) -> String {
        "前の自分から \(count) 件"
    }

    /// 選んだことを、表示中の戒めに数える。やめる・寝かせるは表示中の戒めの「守れた」をそれぞれ 1 増やす。
    /// それでも買うは数を変えない。
    static func apply<Lesson: KeptCountable>(_ decision: BeforeBuyingDecision, to shown: [Lesson]) {
        switch decision {
        case .stop, .wait:
            for lesson in shown {
                lesson.keptCount += 1
            }
        case .buyAnyway:
            break
        }
    }

    /// 選んだあとに出す一言（押したことが分かるように）
    static func message(for decision: BeforeBuyingDecision, shownCount: Int) -> String {
        switch decision {
        case .stop:
            return shownCount > 0 ? "やめました。戒め \(shownCount) 件の「守れた」が増えました" : "やめました"
        case .wait:
            return shownCount > 0 ? "寝かせました。戒め \(shownCount) 件の「守れた」が増えました" : "寝かせました"
        case .buyAnyway:
            return "「それでも買う」を受け取りました"
        }
    }

    /// 選んだあとに入力欄を空にするか。やめる・寝かせるは空にして、同じ戒めを続けて数えないようにする
    static func clearsInput(after decision: BeforeBuyingDecision) -> Bool {
        decision != .buyAnyway
    }
}

extension Lesson: KeptCountable {}
