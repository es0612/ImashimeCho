import SwiftData
import SwiftUI

/// 「戒め帳」画面（#4）: 貯めた戒めを新しい順に並べ、守れた／またやったの回数を見返す。押すと開いて、直す・消すができる。
/// 表示の文は `LessonBook`（View の外の純粋な型）が決める。
struct LessonBookView: View {
    @Query(sort: \Lesson.createdAt, order: .reverse) private var lessons: [Lesson]

    @Environment(\.modelContext) private var modelContext

    @State private var openedLesson: Lesson? = nil
    /// 「消す」を選んだ戒め。開いた画面が閉じ終わってから消す（閉じる途中の画面が、消えた戒めを読まないように）
    @State private var lessonToDelete: Lesson? = nil
    @State private var deleteFailed = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if lessons.isEmpty {
                    TagCard(ground: TechoPalette.background) {
                        Text(LessonBook.emptyMessage)
                            .font(.headline)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LessonBook.countText(lessons.count))
                            .font(.title3.weight(.black))
                        Text("守れた＝買う前に出てきて、やめた・寝かせた回数")
                            .font(.subheadline)
                            .foregroundStyle(TechoPalette.subInk.color)
                    }
                }

                ForEach(lessons) { lesson in
                    Button {
                        openedLesson = lesson
                    } label: {
                        LessonBookRow(lesson: lesson)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background { TechoPalette.background.color.ignoresSafeArea() }
        .foregroundStyle(TechoPalette.ink.color)
        .navigationTitle("戒め帳")
        .sheet(item: $openedLesson, onDismiss: deleteChosenLesson) { lesson in
            LessonDetailView(lesson: lesson) { lessonToDelete = lesson }
        }
        .alert("消せませんでした。もう一度試してください", isPresented: $deleteFailed) {
            Button("閉じる", role: .cancel) {}
        }
    }

    private func deleteChosenLesson() {
        guard let lesson = lessonToDelete else { return }
        lessonToDelete = nil
        modelContext.delete(lesson)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            deleteFailed = true
        }
    }
}

/// 戒め 1 件の行
private struct LessonBookRow: View {
    let lesson: Lesson

    var body: some View {
        let whenAndItem = LessonBook.whenAndItem(createdAt: lesson.createdAt, item: lesson.item)

        TagCard(ground: TechoPalette.background) {
            VStack(alignment: .leading, spacing: 6) {
                Text(lesson.rule)
                    .font(.title3.weight(.black))
                Text(whenAndItem)
                    .font(.subheadline)
                    .foregroundStyle(TechoPalette.subInk.color)
                LessonScore(kept: lesson.keptCount, broke: lesson.brokeCount)
                if !lesson.triggerWords.isEmpty {
                    Text("きっかけ: \(lesson.triggerWords.joined(separator: "、"))")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(TechoPalette.subInk.color)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .contentShape(TagShape())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(LessonBook.accessibilityLabel(
            rule: lesson.rule,
            whenAndItem: whenAndItem,
            kept: lesson.keptCount,
            broke: lesson.brokeCount,
            triggerWords: lesson.triggerWords
        ))
        .accessibilityHint("押すと、直す・消すができます")
        .accessibilityAddTraits(.isButton)
    }
}

/// 守れた・またやったの回数。大きい文字で横に入らないときは縦に並べる
private struct LessonScore: View {
    let kept: Int
    let broke: Int

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) { counts }
            VStack(alignment: .leading, spacing: 2) { counts }
        }
        .font(.subheadline.weight(.heavy))
    }

    @ViewBuilder
    private var counts: some View {
        KeptMarks(kept: kept)
        Text("またやった \(broke)")
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(TechoPalette.shu.color)
    }
}

/// 戒めを開いた画面。直す・「またやった」を 1 増やす・消す
private struct LessonDetailView: View {
    let lesson: Lesson
    /// 「消す」を選んだときに呼ぶ。実際に消すのは、この画面が閉じてから呼ぶ側が行う
    let onDelete: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var draft: LessonDraft
    @State private var message: String? = nil
    @State private var isConfirmingDelete = false
    @FocusState private var focusedField: LessonFields.Field?

    init(lesson: Lesson, onDelete: @escaping () -> Void) {
        self.lesson = lesson
        self.onDelete = onDelete
        _draft = State(initialValue: LessonDraft(lesson: lesson))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    LessonScore(kept: lesson.keptCount, broke: lesson.brokeCount)
                    Button("またやった（1 増やす）", action: recordBroke)
                        .buttonStyle(TechoButtonStyle())

                    LessonFields(draft: $draft, focusedField: $focusedField)

                    if let message { TechoMessage(text: message) }

                    Button("この戒めを消す") { isConfirmingDelete = true }
                        .buttonStyle(TechoButtonStyle(kind: .plain))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .background { TechoPalette.background.color.ignoresSafeArea() }
            .foregroundStyle(TechoPalette.ink.color)
            .navigationTitle("戒めを直す")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: save)
                }
            }
            .confirmationDialog("この戒めを消しますか？", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("消す", role: .destructive) {
                    onDelete()
                    dismiss()
                }
                Button("やめる", role: .cancel) {}
            } message: {
                Text("守れた・またやったの回数も消えます。元には戻せません。")
            }
        }
        // 直している途中で、下に払って閉じて消えないようにする
        .interactiveDismissDisabled(draft != LessonDraft(lesson: lesson))
    }

    private func recordBroke() {
        lesson.brokeCount += 1
        do {
            try modelContext.save()
            message = nil
        } catch {
            lesson.brokeCount -= 1
            message = "保存できませんでした。もう一度押してください"
        }
    }

    /// 空のときに理由を出すため、ボタンは押せるままにして、ここで止める
    private func save() {
        let before = LessonDraft(lesson: lesson)
        guard draft.apply(to: lesson) else {
            message = LessonDraft.missingRuleMessage
            return
        }
        do {
            try modelContext.save()
            dismiss()
        } catch {
            // 画面の入力は残したまま、もう一度押せるようにする
            before.apply(to: lesson)
            message = "保存できませんでした。もう一度押してください"
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        LessonBookView()
    }
    .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
