import SwiftUI

/// 戒め 1 件の入力欄 4 つ。「戒めを足す」と、戒め帳で開いて直す画面の両方で使う。
struct LessonFields: View {
    @Binding var draft: LessonDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            field("何を買った？", example: "例: 首かけの Bluetooth マイク", text: $draft.item)
            field("何が起きた？", example: "例: 配信で「前より音が悪い」と言われた", text: $draft.whatHappened)
            field("次はこうする（1 行）", example: "例: マイクは有線を選ぶ", text: $draft.rule)
            field("思い出すきっかけの言葉（、で区切る）", example: "例: マイク、Bluetooth、配信", text: $draft.triggerText)
        }
    }

    private func field(_ title: String, example: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(TechoPalette.label)
            TextField(example, text: text, axis: .vertical)
                .textFieldStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.card))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(TechoPalette.fieldBorder, lineWidth: 2))
                .accessibilityLabel(title)
        }
    }
}
