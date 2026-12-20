import Foundation

/// 照合に使うのは「きっかけの言葉」だけ。テストで SwiftData を使わずに済むよう、プロトコルにしている。
protocol LessonMatchable {
    var triggerWords: [String] { get }
}

/// 買いたい物の文字列と戒めの一覧から、関係する戒めだけを選ぶ。
///
/// 端末の中の文字の一致だけで決める（意味での照合や外部 API は使わない。CLAUDE.md）。
/// きっかけの言葉のどれかが、入力に部分一致すれば合う。
enum LessonMatcher {
    /// 入力に合う戒めを、渡された順のまま返す。入力が空（空白だけを含む）なら空を返す。
    static func matching<Item: LessonMatchable>(_ input: String, in lessons: [Item]) -> [Item] {
        let query = normalize(input)
        guard !query.isEmpty else { return [] }
        return lessons.filter { lesson in
            lesson.triggerWords.contains { word in
                let key = normalize(word)
                // 空の言葉は何にでも部分一致してしまうので、照合に使わない
                return !key.isEmpty && query.contains(key)
            }
        }
    }

    /// 大文字小文字・全角半角・空白の違いを揃える。
    ///
    /// NFKC（互換分解 → 正規合成）で、全角英数字は半角に、半角カナは全角カナにそろう。
    /// そのあと小文字にし、空白（全角の空白・改行を含む）を取り除く。
    static func normalize(_ text: String) -> String {
        let folded = text.precomposedStringWithCompatibilityMapping.lowercased()
        return String(folded.filter { !$0.isWhitespace })
    }
}
