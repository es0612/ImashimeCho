import Foundation
import Testing
@testable import ImashimeCho

/// 文字と地の色の組が読めるか（WCAG の比。小さい文字は 4.5 以上、線は 3 以上）
struct TechoPaletteTests {
    struct Pair: Sendable, CustomTestStringConvertible {
        let name: String
        let front: TechoTone
        let back: TechoTone
        var minimum = 4.5
        var testDescription: String { name }
    }

    static let pairs = [
        Pair(name: "白/紺", front: TechoPalette.onAi, back: TechoPalette.ai),
        Pair(name: "文字/生成り", front: TechoPalette.ink, back: TechoPalette.background),
        Pair(name: "文字/荷札", front: TechoPalette.ink, back: TechoPalette.card),
        Pair(name: "補助/生成り", front: TechoPalette.subInk, back: TechoPalette.background),
        Pair(name: "補助/荷札", front: TechoPalette.subInk, back: TechoPalette.card),
        Pair(name: "守れた/荷札", front: TechoPalette.ai, back: TechoPalette.card),
        Pair(name: "判子/荷札", front: TechoPalette.shu, back: TechoPalette.card),
        Pair(name: "白/朱のボタン", front: TechoPalette.onShu, back: TechoPalette.shu),
        Pair(name: "白/深い紺の台", front: TechoPalette.onAi, back: TechoPalette.aiDeep),
        Pair(name: "朱のボタン/深い紺の台", front: TechoPalette.shu, back: TechoPalette.aiDeep, minimum: 3),
        Pair(name: "朱の線/紺", front: TechoPalette.ribbonOnAi, back: TechoPalette.ai, minimum: 3),
    ]

    @Test(arguments: pairs) func 文字は地の上で読める(pair: Pair) {
        #expect(Self.contrast(pair.front.hex, pair.back.hex) >= pair.minimum)
    }

    private static func contrast(_ a: UInt32, _ b: UInt32) -> Double {
        let (x, y) = (luminance(a), luminance(b))
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    private static func luminance(_ hex: UInt32) -> Double {
        func linear(_ shift: UInt32) -> Double {
            let value = Double((hex >> shift) & 0xFF) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
}
