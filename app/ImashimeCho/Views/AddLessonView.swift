import SwiftData
import SwiftUI

/// 「戒めを足す」画面（#3）: 失敗した買い物を 1 行の判断の軸にして残す。
/// 保存できるかの判断と、きっかけの言葉の区切り方は `LessonDraft`（View の外の純粋な型）が行う。
struct AddLessonView: View {
    @Environment(\.modelContext) private var modelContext

    @State private var draft = LessonDraft()
    @State private var message: String? = nil
    @FocusState private var focusedField: LessonFields.Field?

    // キーボードが出ている間に、ボタンが見える所まで動かすための位置（#29）
    @State private var fieldPositions: [LessonFields.Field: ClosedRange<CGFloat>] = [:]
    @State private var saveButtonBottom: CGFloat = 0
    /// タイトルとキーボードを除いた、中身の見える高さ
    @State private var visibleHeight: CGFloat = 0
    /// 欄を上端に寄せた直後。大きいタイトルが縮んで見える高さが増えたら、ボタンまで入るかをもう一度だけ見る
    @State private var waitsForTitleToShrink = false

    private static let saveButtonID = "saveButton"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    LessonFields(draft: $draft, focusedField: $focusedField) { field, position in
                        fieldPositions[field] = position
                    }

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
                    .id(Self.saveButtonID)
                    .onGeometryChange(for: CGFloat.self) { geometry in
                        geometry.frame(in: .named(LessonFields.positionSpace)).maxY
                    } action: { bottom in
                        saveButtonBottom = bottom
                        // 書いている欄が 2 行に伸びると、ボタンがキーボードの下へ押し出される
                        if scrollTarget == .saveButton { scrollToSaveButton(proxy) }
                    }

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
                .coordinateSpace(name: LessonFields.positionSpace)
            }
            .scrollDismissesKeyboard(.interactively)
            .onGeometryChange(for: CGFloat.self) { geometry in
                geometry.size.height
            } action: { height in
                visibleHeight = height
                guard waitsForTitleToShrink else { return }
                waitsForTitleToShrink = false
                if scrollTarget == .saveButton { scrollToSaveButton(proxy) }
            }
            // キーボードが出きってから動かす（出る途中は、システムも欄が見える所まで動かしている）
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                revealSaveButton(proxy)
            }
            // キーボードを出したまま、別の欄に移ったとき
            .onChange(of: focusedField) {
                revealSaveButton(proxy)
            }
        }
        .background(TechoPalette.background)
        .foregroundStyle(TechoPalette.ink)
        .navigationTitle("戒めを足す")
        .onChange(of: draft) { _, newValue in
            // 次を書き始めたら前の一言は消す（保存して空にしたときは残す）
            if newValue != LessonDraft() { message = nil }
        }
    }

    /// 書いている欄が無ければ nil（動かさない）
    private var scrollTarget: AddLessonScroll.Target? {
        guard let focusedField, let position = fieldPositions[focusedField] else { return nil }
        return AddLessonScroll.target(field: position, saveButtonBottom: saveButtonBottom, visibleHeight: visibleHeight)
    }

    /// ボタンがキーボードの裏に隠れていると、押したつもりでも保存されない（#29）
    private func revealSaveButton(_ proxy: ScrollViewProxy) {
        waitsForTitleToShrink = false
        switch scrollTarget {
        case .saveButton:
            scrollToSaveButton(proxy)
        case .field:
            guard let focusedField else { return }
            waitsForTitleToShrink = true
            proxy.scrollTo(focusedField, anchor: .top)
        case nil:
            break
        }
    }

    private func scrollToSaveButton(_ proxy: ScrollViewProxy) {
        withAnimation {
            // 下端ちょうどに合わせるとキーボードに接するので、少し上で止める
            proxy.scrollTo(Self.saveButtonID, anchor: UnitPoint(x: 0.5, y: 0.96))
        }
    }

    /// 空のときに理由を出すため、ボタンは押せるままにして、ここで止める
    private func save() {
        // 下のタブと、保存した知らせが見えるようにする（#25）
        focusedField = nil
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
