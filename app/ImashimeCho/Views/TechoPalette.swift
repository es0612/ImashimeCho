import SwiftUI

/// 色 1 つ。読みやすさの比をテストで確かめられるように、数で持つ
struct TechoTone: Equatable, Sendable {
    let hex: UInt32

    init(_ hex: UInt32) { self.hex = hex }

    var color: Color {
        Color(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

/// アプリの色はここだけで決める。元はアイコン（紺の地・生成りの紙袋・朱のリボン）。明るい表示の 1 組だけ持つ。
/// 朱は「止める」合図（リボン・前にやったの印・主役のボタン）にだけ使う
enum TechoPalette {
    /// 紺の地（「買う前に」と、上の帯）
    static let ai = TechoTone(0x263F6A)
    static let onAi = TechoTone(0xFFFFFF)
    static let onAiSoft = TechoTone(0xD5DEEF)
    /// 選ぶボタンを置く台。下のタブ（暗い表示）が読めるように、生成りでなく深い紺にする
    static let aiDeep = TechoTone(0x13213F)
    /// 紺の上の朱の線
    static let ribbonOnAi = TechoTone(0xFF7A5E)

    /// 生成りの地
    static let background = TechoTone(0xF5EEE0)
    /// 荷札・欄
    static let card = TechoTone(0xFFFDF7)
    static let ink = TechoTone(0x1B2233)
    /// 補助の文字
    static let subInk = TechoTone(0x4A5160)
    static let fieldBorder = TechoTone(0xCFC7B5)

    static let shu = TechoTone(0xCF3D26)
    static let onShu = TechoTone(0xFFFFFF)
}
