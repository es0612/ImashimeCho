import SwiftData
import SwiftUI

/// 「買う前に」画面（#2）: 買おうとしている物を入れると、合う戒めが「前にやった」の印付きで並び、その場で選べる。
/// 照合は `LessonMatcher`、数え方は `BeforeBuyingLogic`（View の外の純粋な型）が行う。
struct BeforeBuyingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Lesson.createdAt, order: .reverse) private var lessons: [Lesson]

    @State private var input: String
    @State private var resultMessage: String?
    @FocusState private var isInputFocused: Bool

    /// 戒めが 1 件も無いときの案内で「戒めを足す」を押したときに呼ぶ
    private let onAddLesson: () -> Void

    /// `initialInput` はプレビューと画面の確認用（ふだんは空で始まる）
    init(initialInput: String = "", onAddLesson: @escaping () -> Void) {
        _input = State(initialValue: initialInput)
        self.onAddLesson = onAddLesson
    }

    var body: some View {
        let shown = LessonMatcher.matching(input, in: lessons)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("何を買おうとしている？")
                            .font(.subheadline.bold())
                            .foregroundStyle(TechoPalette.label)
                        TextField("例: ワイヤレスイヤホン", text: $input)
                            .focused($isInputFocused)
                            .submitLabel(.done)
                            .textFieldStyle(.plain)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.card))
                            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(TechoPalette.fieldBorder, lineWidth: 2))
                            .onChange(of: input) { _, newValue in
                                // 次の物を打ち始めたら、前の結果の一言は消す（選んだあとに空にしたときは残す）
                                if !newValue.isEmpty { resultMessage = nil }
                            }
                    }

                    switch BeforeBuyingLogic.guidance(lessonCount: lessons.count, input: input, shownCount: shown.count) {
                    case .addFirstLesson:
                        firstLessonCard
                    case .nothing:
                        EmptyView()
                    case .noMatch:
                        Text(BeforeBuyingLogic.noMatchMessage)
                            .foregroundStyle(TechoPalette.subInk)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 14).fill(TechoPalette.card))
                    case .matches:
                        Text(BeforeBuyingLogic.matchSummary(count: shown.count))
                            .font(.subheadline.bold())
                            .foregroundStyle(TechoPalette.shu)
                        ForEach(shown) { lesson in
                            LessonHitCard(lesson: lesson)
                        }
                    }

                    actions(shown: shown)

                    if let resultMessage {
                        Text(resultMessage)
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
            // 戒めが 3 件出るとボタンがキーボードの裏に隠れるので、下へ引いても閉じられるようにする（#16）
            .scrollDismissesKeyboard(.interactively)
            .background(TechoPalette.background)
            .foregroundStyle(TechoPalette.ink)
            .navigationTitle("買う前に")
            .toolbar {
                // キーボードの上に「閉じる」を置き、やめる・寝かせる・それでも買うに届くようにする（#16、もやほり帳の「残す」と同じ形）
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("閉じる") { isInputFocused = false }
                        .accessibilityLabel("キーボードを閉じる")
                }
            }
            #if DEBUG
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if lessons.isEmpty {
                        Button("見本を入れる") { LessonSample.insert(into: modelContext) }
                    }
                }
            }
            #endif
        }
    }

    /// 戒めがまだ 1 件も無いときの案内
    private var firstLessonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(BeforeBuyingLogic.firstLessonMessage)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onAddLesson) {
                Text(AppTab.addLesson.title)
                    .font(.body.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .padding(.horizontal, 6)
                    .background(RoundedRectangle(cornerRadius: 12).fill(TechoPalette.shu))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(TechoPalette.card))
    }

    /// やめる・寝かせる・それでも買う。大きい文字では縦に並べる
    private func actions(shown: [Lesson]) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { actionButtons(shown: shown) }
            VStack(spacing: 8) { actionButtons(shown: shown) }
        }
    }

    @ViewBuilder
    private func actionButtons(shown: [Lesson]) -> some View {
        decisionButton("やめる", decision: .stop, shown: shown, fill: TechoPalette.ok, text: .white)
        decisionButton("寝かせる", decision: .wait, shown: shown, fill: TechoPalette.neutral, text: TechoPalette.ink)
        decisionButton("それでも買う", decision: .buyAnyway, shown: shown, fill: TechoPalette.ai, text: .white)
    }

    private func decisionButton(_ title: String, decision: BeforeBuyingDecision, shown: [Lesson], fill: Color, text: Color) -> some View {
        Button {
            decide(decision, shown: shown)
        } label: {
            Text(title)
                .font(.body.bold())
                .foregroundStyle(text)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 6)
                .background(RoundedRectangle(cornerRadius: 12).fill(fill))
        }
        .buttonStyle(.plain)
    }

    private func decide(_ decision: BeforeBuyingDecision, shown: [Lesson]) {
        isInputFocused = false
        BeforeBuyingLogic.apply(decision, to: shown)
        try? modelContext.save()
        let message = BeforeBuyingLogic.message(for: decision, shownCount: shown.count)
        if BeforeBuyingLogic.clearsInput(after: decision) {
            input = ""
        }
        resultMessage = message
    }
}

/// 合った戒め 1 件。「前にやった」の印を付ける
private struct LessonHitCard: View {
    let lesson: Lesson

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("前にやった")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 8).fill(TechoPalette.shu))
                .rotationEffect(.degrees(3))
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(lesson.rule)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            if let detail = BeforeBuyingLogic.detailText(item: lesson.item, whatHappened: lesson.whatHappened) {
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(TechoPalette.subInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("守れた \(lesson.keptCount)")
                .font(.footnote.bold())
                .foregroundStyle(TechoPalette.ok)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(TechoPalette.card))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(TechoPalette.shu, lineWidth: 2))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(BeforeBuyingLogic.hitAccessibilityLabel(
            rule: lesson.rule, item: lesson.item, whatHappened: lesson.whatHappened, kept: lesson.keptCount
        ))
    }
}

/// 試作（docs/prototype.html）の色。紺（藍）と朱色、手帳ふうの生成り
enum TechoPalette {
    static let background = Color(red: 0xF7 / 255, green: 0xF4 / 255, blue: 0xEC / 255)
    static let card = Color(red: 0xFF / 255, green: 0xFD / 255, blue: 0xF8 / 255)
    static let ink = Color(red: 0x1B / 255, green: 0x22 / 255, blue: 0x33 / 255)
    static let subInk = Color(red: 0x5A / 255, green: 0x60 / 255, blue: 0x70 / 255)
    static let label = Color(red: 0x4A / 255, green: 0x51 / 255, blue: 0x60 / 255)
    static let shu = Color(red: 0xD9 / 255, green: 0x45 / 255, blue: 0x2B / 255)
    static let ai = Color(red: 0x26 / 255, green: 0x40 / 255, blue: 0x6B / 255)
    static let ok = Color(red: 0x2F / 255, green: 0x8A / 255, blue: 0x5B / 255)
    static let neutral = Color(red: 0xE4 / 255, green: 0xDF / 255, blue: 0xD2 / 255)
    static let fieldBorder = Color(red: 0xCF / 255, green: 0xC7 / 255, blue: 0xB5 / 255)
}

#if DEBUG
/// シミュレータで画面を確かめるための見本（試作 docs/prototype.html と同じ 3 件）。本番のビルドには入らない
enum LessonSample {
    static func insert(into context: ModelContext) {
        context.insert(Lesson(
            item: "ワイヤレスのピンマイク",
            whatHappened: "話す声がこもり、聞き手に聞き返された",
            rule: "Bluetooth は聞く＋話すを同時にすると音が落ちる。マイクとしては買わない",
            triggerWords: ["bluetooth", "マイク", "ピンマイク", "ワイヤレス"]
        ))
        context.insert(Lesson(
            item: "紹介ページが綺麗だったイヤホン",
            whatHappened: "1 回試して引き出しへ",
            rule: "紹介ページでなく、自分と同じ使い方の人の声を 3 つ読んでから",
            triggerWords: ["イヤホン", "ワイヤレス", "ノイキャン", "bluetooth"]
        ))
        context.insert(Lesson(
            item: "大きいスタンドマイク",
            whatHappened: "机に置けず、結局前のを使う",
            rule: "置き場所の幅を測ってから買う",
            triggerWords: ["スタンド", "マイク", "机"]
        ))
        try? context.save()
    }
}

#Preview {
    BeforeBuyingView(initialInput: "Bluetooth のピンマイク") {}
        .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
