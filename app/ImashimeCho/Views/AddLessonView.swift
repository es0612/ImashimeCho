import SwiftData
import SwiftUI

/// 「戒めを足す」画面（#3）: 失敗した買い物を 1 行の判断の軸にして残す。
/// 保存できるかの判断と、きっかけの言葉の区切り方は `LessonDraft`（View の外の純粋な型）が行う。
struct AddLessonView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var draft = LessonDraft()
    @State private var message: String? = nil
    @FocusState private var isFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                LessonFields(draft: $draft, isFocused: $isFocused)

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
        .scrollDismissesKeyboard(.interactively)
        .background(TechoPalette.background)
        .foregroundStyle(TechoPalette.ink)
        .navigationTitle("戒めを足す")
        .onChange(of: draft) { _, newValue in
            // 次を書き始めたら前の一言は消す（保存して空にしたときは残す）
            if newValue != LessonDraft() { message = nil }
        }
    }

    /// 空のときに理由を出すため、ボタンは押せるままにして、ここで止める
    private func save() {
        // 下のタブと、保存した知らせが見えるようにする（#25）
        isFocused = false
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
