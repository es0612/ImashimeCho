import Foundation

/// 照合に使うのは「きっかけの言葉」だけ。テストで SwiftData を使わずに済むよう、プロトコルにしている。
protocol LessonMatchable {
    var triggerWords: [String] { get }
}

/// 買いたい物の文字列と戒めの一覧から、関係する戒めだけを選ぶ。
///
/// 端末の中の文字の一致だけで決める（意味での照合や外部 API は使わない。CLAUDE.md）。
/// きっかけの言葉のどれかが、入力に部分一致すれば合う。
/// 入力が 3 文字以上なら、逆向き（入力が、きっかけの言葉に部分一致する）でも合う（#11）。
enum LessonMatcher {
    /// 逆向きの一致を見始める文字数（そろえた後の入力で数える）。
    /// 打っている途中の 1〜2 文字で、関係の無い戒めが一斉に出るのを防ぐ
    static let minimumReverseMatchLength = 3

    /// 語の終わりの「ー」を外したあとに残っていてほしい文字数。
    /// 短い言葉まで外すと「スキー」が「スキンケア」に、「キー」が「キッチン」に合ってしまう
    static let minimumLengthWithoutLongVowel = 3

    /// 入力に合う戒めを、渡された順のまま返す。入力が空（空白だけを含む）なら空を返す。
    static func matching<Item: LessonMatchable>(_ input: String, in lessons: [Item]) -> [Item] {
        let query = normalize(input)
        guard !query.isEmpty else { return [] }
        let looksBothWays = query.count >= minimumReverseMatchLength
        return lessons.filter { lesson in
            lesson.triggerWords.contains { word in
                let key = normalize(word)
                // 空の言葉は何にでも部分一致してしまうので、照合に使わない
                guard !key.isEmpty else { return false }
                return query.contains(key) || (looksBothWays && key.contains(query))
            }
        }
    }

    /// 大文字小文字・全角半角・空白・ひらがなとカタカナ・語の終わりの「ー」の違いを揃える。
    ///
    /// NFKC（互換分解 → 正規合成）で、全角英数字は半角に、半角カナは全角カナにそろう。
    /// そのあと小文字にし、空白（全角の空白・改行を含む）を取り除き、ひらがなをカタカナにする。
    /// 最後に、終わりの「ー」を外す（「スピーカー」と「スピーカ」を同じにする）。
    static func normalize(_ text: String) -> String {
        let folded = text.precomposedStringWithCompatibilityMapping.lowercased()
        var result = katakana(String(folded.filter { !$0.isWhitespace }))
        while result.hasSuffix("ー"), result.count > minimumLengthWithoutLongVowel {
            result.removeLast()
        }
        return result
    }

    /// ひらがな（ぁ〜ゖ）をカタカナにする。Unicode では、同じ並びで 0x60 だけ後ろにある
    private static func katakana(_ text: String) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in text.unicodeScalars {
            if (0x3041...0x3096).contains(scalar.value), let kana = Unicode.Scalar(scalar.value + 0x60) {
                scalars.append(kana)
            } else {
                scalars.append(scalar)
            }
        }
        return String(scalars)
    }
}
