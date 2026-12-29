import SwiftUI

/// 戒め 1 件の入力欄 4 つ。「戒めを足す」と、戒め帳で開いて直す画面の両方で使う。
struct LessonFields: View {
    @Binding var draft: LessonDraft
    /// 4 つの欄のどれかに書いている間は true。false にするとキーボードが閉じる（#25）
    let isFocused: FocusState<Bool>.Binding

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
                .focused(isFocused)
                .submitLabel(.done)
                // 縦に伸びる欄は改行キーを押すと改行が入るので、入ったら戻して閉じる。
                // キーボードの上に「閉じる」の帯を置くと、見えている「戒め帳に入れる」の前に重なって押せなくなる（#25）
                .onChange(of: text.wrappedValue) { oldValue, newValue in
                    guard LessonDraft.isReturnKey(from: oldValue, to: newValue) else { return }
                    text.wrappedValue = oldValue
                    isFocused.wrappedValue = false
                }
                .textFieldStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.card))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(TechoPalette.fieldBorder, lineWidth: 2))
                .accessibilityLabel(title)
        }
    }
}
