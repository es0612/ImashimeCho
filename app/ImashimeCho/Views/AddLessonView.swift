import SwiftData
import SwiftUI

/// 「戒めを足す」画面（#3）: 失敗した買い物を 1 行の判断の軸にして残す。
/// 保存できるかの判断と、きっかけの言葉の区切り方は `LessonDraft`（View の外の純粋な型）が行う。
struct AddLessonView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var draft = LessonDraft()
    @State private var message: String? = nil

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                field("何を買った？", example: "例: 首かけの Bluetooth マイク", text: $draft.item)
                field("何が起きた？", example: "例: 配信で「前より音が悪い」と言われた", text: $draft.whatHappened)
                field("次はこうする（1 行）", example: "例: マイクは有線を選ぶ", text: $draft.rule)
                field("思い出すきっかけの言葉（、で区切る）", example: "例: マイク、Bluetooth、配信", text: $draft.triggerText)

                Button(action: save) {
                    Text("戒め帳に入れる")
                        .font(.body.bold())
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .padding(.horizontal, 6)
                        .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.ai))
                }
                .buttonStyle(.plain)

                if let message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.ink))
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(TechoPalette.background)
        .foregroundStyle(TechoPalette.ink)
        .navigationTitle("戒めを足す")
        .onChange(of: draft) { _, newValue in
            // 次を書き始めたら前の一言は消す（保存して空にしたときは残す）
            if newValue != LessonDraft() { message = nil }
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

    /// 空のときに理由を出すため、ボタンは押せるままにして、ここで止める
    private func save() {
        guard let lesson = draft.makeLesson(createdAt: .now) else {
            message = LessonDraft.missingRuleMessage
            return
        }
        modelContext.insert(lesson)
        do {
            try modelContext.save()
        } catch {
            // 入力は残したまま、もう一度押せるようにする
            modelContext.delete(lesson)
            message = "保存できませんでした。もう一度押してください"
            return
        }
        message = lesson.triggerWords.isEmpty ? LessonDraft.savedWithoutTriggerMessage : LessonDraft.savedMessage
        draft = LessonDraft()
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        AddLessonView()
    }
    .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
