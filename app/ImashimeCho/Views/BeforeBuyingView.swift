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

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// やめた・寝かせた回数（手ざわりを返すきっかけ）
    @State private var heldBackCount = 0

    var body: some View {
        let shown = LessonMatcher.matching(input, in: lessons)
        let guidance = BeforeBuyingLogic.guidance(lessonCount: lessons.count, input: input, shownCount: shown.count)
        // 何を買うか入れるまでは、選ぶものが無いので出さない
        let canDecide = BeforeBuyingLogic.canDecide(input: input)

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    question

                    if let resultMessage { result(resultMessage) }

                    switch guidance {
                    case .addFirstLesson:
                        firstLesson
                    case .nothing:
                        if resultMessage == nil { waiting }
                    case .noMatch:
                        Text(BeforeBuyingLogic.noMatchMessage)
                            .font(.headline)
                    case .matches:
                        matches(shown)
                    }

                    // 特大の文字では下に固定すると戒めが見えなくなるので、中身の最後に置く
                    if canDecide, typeSize.isAccessibilitySize {
                        decisionPanel(shown: shown)
                            .clipShape(RoundedRectangle(cornerRadius: 32))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            // 戒めが 3 件出るとボタンがキーボードの裏に隠れるので、下へ引いても閉じられるようにする（#16）
            .scrollDismissesKeyboard(.interactively)
            .background { TechoPalette.ai.color.ignoresSafeArea() }
            .foregroundStyle(TechoPalette.onAi.color)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // 書いている間は、出てきた戒めを見せるために引っこめる
                if canDecide, !typeSize.isAccessibilitySize, !isInputFocused {
                    decisionPanel(shown: shown)
                        .background {
                            // 下のタブの後ろまで続ける
                            UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32)
                                .fill(TechoPalette.background.color)
                                .ignoresSafeArea(edges: .bottom)
                        }
                        .transition(.move(edge: .bottom))
                } else if isInputFocused {
                    closeKeyboardButton
                }
            }
            .animation(reduceMotion ? nil : .spring(duration: 0.35), value: canDecide && !isInputFocused)
            .navigationTitle("買う前に")
            .navigationBarTitleDisplayMode(.inline)
            .techoNavigationBar()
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
        .sensoryFeedback(.success, trigger: heldBackCount)
        // 前の失敗が出てきたら、手にも伝える
        .sensoryFeedback(trigger: shown.count) { old, new in new > old ? .impact(weight: .heavy) : nil }
    }

    /// やめる・寝かせる・それでも買うに届くように、キーボードのすぐ上に置く（#16、もやほり帳の「残す」と同じ形）
    private var closeKeyboardButton: some View {
        Button("閉じる") { isInputFocused = false }
            .font(.subheadline.bold())
            .foregroundStyle(TechoPalette.ink.color)
            .padding(.horizontal, 20)
            .frame(minHeight: 44)
            .background(TechoPalette.background.color, in: Capsule())
            .contentShape(Capsule())
            .buttonStyle(.plain)
            .shadow(color: .black.opacity(0.2), radius: 5, y: 2)
            .padding(.trailing, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .accessibilityLabel("キーボードを閉じる")
    }

    // MARK: 聞く

    private var question: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("何を買おうとしている？")
                .font(.headline)
            TextField(
                "例: ワイヤレスイヤホン",
                text: $input,
                prompt: Text("例: ワイヤレスイヤホン").foregroundStyle(TechoPalette.onAiSoft.color.opacity(0.75))
            )
            .focused($isInputFocused)
            .submitLabel(.done)
            .textFieldStyle(.plain)
            .font(.title.weight(.black))
            .minimumScaleFactor(0.6)
            .tint(TechoPalette.ribbonOnAi.color)
            .frame(minHeight: 52)
            .onChange(of: input) { _, newValue in
                // 次の物を打ち始めたら、前の結果の一言は消す（選んだあとに空にしたときは残す）
                if !newValue.isEmpty { resultMessage = nil }
            }
            Capsule()
                .fill(TechoPalette.ribbonOnAi.color)
                .frame(height: 4)
        }
        .contentShape(Rectangle())
        .onTapGesture { isInputFocused = true }
    }

    /// まだ何も入れていないとき
    private var waiting: some View {
        VStack(spacing: 20) {
            BagView(size: 176)
            Text("買いたい物を入れると、\n前の自分の戒めが出ます")
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 32)
    }

    /// 戒めがまだ 1 件も無いときの案内
    private var firstLesson: some View {
        VStack(spacing: 20) {
            BagView(size: 144)
            Text(BeforeBuyingLogic.firstLessonMessage)
                .font(.headline)
                .fixedSize(horizontal: false, vertical: true)
            Button(AppTab.addLesson.title, action: onAddLesson)
                .buttonStyle(TechoButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    /// 選んだあとの一言。やめた・寝かせたときは、リボンを結んだ袋がはねる
    private func result(_ message: String) -> some View {
        VStack(spacing: 16) {
            if heldBackCount > 0, input.isEmpty {
                PoppingBag(size: 144).id(heldBackCount)
            }
            Text(message)
                .font(.title3.weight(.black))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    // MARK: 前の自分の戒め

    private func matches(_ shown: [Lesson]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("待って。\(BeforeBuyingLogic.matchSummary(count: shown.count))")
                .font(.title3.weight(.black))
                .fixedSize(horizontal: false, vertical: true)
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, lesson in
                LessonHitCard(lesson: lesson)
                    // ひもで下がった札らしく、1 枚ずつ少し傾ける
                    .rotationEffect(.degrees(typeSize.isAccessibilitySize ? 0 : (index.isMultiple(of: 2) ? -1 : 0.8)))
            }
        }
    }

    // MARK: 選ぶ

    /// やめる・寝かせる・それでも買う。大きい文字では縦に並べる
    private func decisionPanel(shown: [Lesson]) -> some View {
        VStack(spacing: 8) {
            Button("やめる") { decide(.stop, shown: shown) }
                .buttonStyle(TechoButtonStyle())
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { otherButtons(shown: shown) }
                VStack(spacing: 8) { otherButtons(shown: shown) }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 12)
        .background(typeSize.isAccessibilitySize ? TechoPalette.background.color : .clear)
    }

    @ViewBuilder
    private func otherButtons(shown: [Lesson]) -> some View {
        Button("寝かせる") { decide(.wait, shown: shown) }
            .buttonStyle(TechoButtonStyle(kind: .outline))
        Button("それでも買う") { decide(.buyAnyway, shown: shown) }
            .buttonStyle(TechoButtonStyle(kind: .plain))
    }

    private func decide(_ decision: BeforeBuyingDecision, shown: [Lesson]) {
        isInputFocused = false
        BeforeBuyingLogic.apply(decision, to: shown)
        try? modelContext.save()
        let message = BeforeBuyingLogic.message(for: decision, shownCount: shown.count)
        if BeforeBuyingLogic.clearsInput(after: decision) {
            input = ""
            heldBackCount += 1
        }
        resultMessage = message
    }
}

/// 合った戒め 1 件の荷札。「前にやった」の判子を押す
private struct LessonHitCard: View {
    let lesson: Lesson
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TagCard(ground: TechoPalette.ai) {
            let layout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                : AnyLayout(HStackLayout(alignment: .top, spacing: 8))
            layout {
                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.rule)
                        .font(.title3.weight(.black))
                    if let detail = BeforeBuyingLogic.detailText(item: lesson.item, whatHappened: lesson.whatHappened) {
                        Text(detail)
                            .font(.subheadline)
                            .foregroundStyle(TechoPalette.subInk.color)
                    }
                    KeptMarks(kept: lesson.keptCount)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                DoneBeforeStamp()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(BeforeBuyingLogic.hitAccessibilityLabel(
            rule: lesson.rule, item: lesson.item, whatHappened: lesson.whatHappened, kept: lesson.keptCount
        ))
    }
}

/// やめた・寝かせたときに、大きくはねる紙袋
private struct PoppingBag: View {
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        BagView(size: size)
            .scaleEffect(hasAppeared || reduceMotion ? 1 : 0.5)
            .onAppear {
                withAnimation(.spring(duration: 0.55, bounce: 0.5)) { hasAppeared = true }
            }
    }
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
