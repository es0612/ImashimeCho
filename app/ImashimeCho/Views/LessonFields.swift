import SwiftUI

/// 戒め 1 件の入力欄 4 つ。「戒めを足す」と、戒め帳で開いて直す画面の両方で使う。
struct LessonFields: View {
    enum Field: Hashable, Sendable {
        case item, whatHappened, rule, triggers
    }

    @Binding var draft: LessonDraft
    /// 書いている欄。nil にするとキーボードが閉じる（#25）
    let focusedField: FocusState<Field?>.Binding
    /// 欄の上端と下端を知らせる（#29）。位置は `positionSpace` の名前を付けた入れ物の中で測る
    var onPositionChange: (Field, ClosedRange<CGFloat>) -> Void = { _, _ in }

    static let positionSpace = "LessonFields.position"

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            field(.item, "何を買った？", example: "例: 首かけの Bluetooth マイク", text: $draft.item)
            field(.whatHappened, "何が起きた？", example: "例: 配信で「前より音が悪い」と言われた", text: $draft.whatHappened)
            field(.rule, "次はこうする（1 行）", example: "例: マイクは有線を選ぶ", text: $draft.rule)
            field(.triggers, "思い出すきっかけの言葉（、で区切る）", example: "例: マイク、Bluetooth、配信", text: $draft.triggerText)
        }
    }

    private func field(_ field: Field, _ title: String, example: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.heavy))
            TextField(example, text: text, axis: .vertical)
                .focused(focusedField, equals: field)
                .submitLabel(.done)
                // 縦に伸びる欄は改行キーを押すと改行が入るので、入ったら戻して閉じる。
                // キーボードの上に「閉じる」の帯を置くと、見えている「戒め帳に入れる」の前に重なって押せなくなる（#25）
                .onChange(of: text.wrappedValue) { oldValue, newValue in
                    guard LessonDraft.isReturnKey(from: oldValue, to: newValue) else { return }
                    text.wrappedValue = oldValue
                    focusedField.wrappedValue = nil
                }
                .textFieldStyle(.plain)
                // 買う前に出てくるのは「次はこうする」なので、ここだけ大きく書く
                .font(field == .rule ? .title3.weight(.black) : .body.weight(.medium))
                .tint(TechoPalette.shu.color)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(TechoPalette.card.color, in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder((field == .rule ? TechoPalette.shu : TechoPalette.fieldBorder).color, lineWidth: 2)
                }
                .accessibilityLabel(title)
        }
        .id(field)
        .onGeometryChange(for: ClosedRange<CGFloat>.self) { geometry in
            let frame = geometry.frame(in: .named(Self.positionSpace))
            return frame.minY...frame.maxY
        } action: { position in
            onPositionChange(field, position)
        }
    }
}
