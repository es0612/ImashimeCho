import SwiftUI

/// 荷札の形。左の角を落とす
struct TagShape: Shape {
    /// 左の角を落とす幅
    static let notch: CGFloat = 34

    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 14
        let cut = min(44, rect.height * 0.3)
        return Path { path in
            path.move(to: CGPoint(x: rect.minX + Self.notch, y: rect.minY))
            path.addArc(
                tangent1End: CGPoint(x: rect.maxX, y: rect.minY),
                tangent2End: CGPoint(x: rect.maxX, y: rect.midY),
                radius: radius
            )
            path.addArc(
                tangent1End: CGPoint(x: rect.maxX, y: rect.maxY),
                tangent2End: CGPoint(x: rect.midX, y: rect.maxY),
                radius: radius
            )
            path.addLine(to: CGPoint(x: rect.minX + Self.notch, y: rect.maxY))
            path.addArc(
                tangent1End: CGPoint(x: rect.minX, y: rect.maxY - cut),
                tangent2End: CGPoint(x: rect.minX, y: rect.midY),
                radius: radius
            )
            path.addArc(
                tangent1End: CGPoint(x: rect.minX, y: rect.minY + cut),
                tangent2End: CGPoint(x: rect.minX + Self.notch, y: rect.minY),
                radius: radius
            )
            path.closeSubpath()
        }
    }
}

/// 戒め 1 件の荷札。穴に朱のひもが通り、画面の左の端へ伸びる
struct TagCard<Content: View>: View {
    /// 札を置く地の色（穴から見える色）
    let ground: TechoTone
    @ViewBuilder let content: Content

    var body: some View {
        content
            .foregroundStyle(TechoPalette.ink.color)
            .padding(.leading, 50)
            .padding(.trailing, 16)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, minHeight: 108, alignment: .leading)
            .background {
                TagShape()
                    .fill(TechoPalette.card.color)
                    .shadow(color: .black.opacity(0.14), radius: 5, y: 3)
            }
            .overlay(alignment: .leading) {
                ZStack {
                    Circle()
                        .fill(ground.color)
                        .frame(width: 18, height: 18)
                    TagString()
                        .stroke(
                            (ground == TechoPalette.ai ? TechoPalette.ribbonOnAi : TechoPalette.shu).color,
                            style: StrokeStyle(lineWidth: 4, lineCap: .round)
                        )
                        .frame(width: 18, height: 18)
                }
                .padding(.leading, 17)
                .accessibilityHidden(true)
            }
    }
}

/// 穴から左の端へ伸びるひも
private struct TagString: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.midY))
            path.addCurve(
                to: CGPoint(x: rect.minX - 40, y: rect.midY - 2),
                control1: CGPoint(x: rect.minX - 6, y: rect.midY - 14),
                control2: CGPoint(x: rect.minX - 22, y: rect.midY + 8)
            )
        }
    }
}

/// 「前にやった」の判子。出たときに、上から押される
struct DoneBeforeStamp: View {
    @ScaledMetric(relativeTo: .footnote) private var scaledSize: CGFloat = 64
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    private var isPressed: Bool { hasAppeared || reduceMotion }

    var body: some View {
        let size = min(scaledSize, 120)
        Text("前に\nやった")
            .font(.footnote.weight(.black))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .foregroundStyle(TechoPalette.shu.color)
            .padding(size * 0.15)
            .frame(width: size, height: size)
            .overlay(Circle().strokeBorder(TechoPalette.shu.color, lineWidth: 3))
            .rotationEffect(.degrees(11))
            .scaleEffect(isPressed ? 1 : 1.7)
            .opacity(isPressed ? 1 : 0)
            .onAppear {
                withAnimation(.spring(duration: 0.35, bounce: 0.3).delay(0.1)) { hasAppeared = true }
            }
    }
}

/// 守れた回数。回数の文字と、5 つまでの丸い印
struct KeptMarks: View {
    let kept: Int

    private static let limit = 5

    var body: some View {
        // 大きい文字で横に入らないときは、印を下の行に送る
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 6) {
                count
                marks
            }
            VStack(alignment: .leading, spacing: 4) {
                count
                marks
            }
        }
        .foregroundStyle(TechoPalette.ai.color)
    }

    private var count: some View {
        Text("守れた \(kept)")
            .font(.subheadline.weight(.heavy))
            .lineLimit(1)
            .fixedSize()
    }

    private var marks: some View {
        HStack(spacing: 4) {
            ForEach(0..<min(kept, Self.limit), id: \.self) { _ in
                Image(systemName: "checkmark.circle.fill")
                    .font(.subheadline)
            }
        }
        .accessibilityHidden(true)
    }
}

/// アイコンと同じ、リボンの付いた紙袋
struct BagView: View {
    let size: CGFloat

    var body: some View {
        ZStack {
            BagHandle(inset: 0.3).stroke(TechoPalette.card.color, lineWidth: size * 0.035)
            BagHandle(inset: 0.38).stroke(TechoPalette.card.color, lineWidth: size * 0.035)
            BagBody().fill(TechoPalette.card.color)
            BagRibbon()
                .stroke(
                    TechoPalette.shu.color,
                    style: StrokeStyle(lineWidth: size * 0.065, lineCap: .round, lineJoin: .round)
                )
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

private struct BagBody: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.addLines([
                CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY + rect.height * 0.3),
                CGPoint(x: rect.minX + rect.width * 0.8, y: rect.minY + rect.height * 0.3),
                CGPoint(x: rect.minX + rect.width * 0.87, y: rect.minY + rect.height * 0.98),
                CGPoint(x: rect.minX + rect.width * 0.13, y: rect.minY + rect.height * 0.98),
            ])
            path.closeSubpath()
        }
    }
}

private struct BagHandle: Shape {
    let inset: CGFloat

    func path(in rect: CGRect) -> Path {
        let (left, right) = (rect.minX + rect.width * inset, rect.maxX - rect.width * inset)
        let bottom = rect.minY + rect.height * 0.32
        let top = rect.minY + rect.height * (inset < 0.35 ? -0.02 : 0.06)
        return Path { path in
            path.move(to: CGPoint(x: left, y: bottom))
            path.addCurve(
                to: CGPoint(x: right, y: bottom),
                control1: CGPoint(x: left, y: top),
                control2: CGPoint(x: right, y: top)
            )
        }
    }
}

private struct BagRibbon: Shape {
    func path(in rect: CGRect) -> Path {
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        return Path { path in
            // 袋に回した帯
            path.move(to: point(0.17, 0.6))
            path.addLine(to: point(0.83, 0.6))
            // ちょう結びの左右の輪
            for side in [CGFloat(-1), 1] {
                path.move(to: point(0.5, 0.6))
                path.addCurve(
                    to: point(0.5, 0.6),
                    control1: point(0.5 + side * 0.34, 0.36),
                    control2: point(0.5 + side * 0.34, 0.74)
                )
                path.move(to: point(0.5, 0.6))
                path.addQuadCurve(to: point(0.5 + side * 0.11, 0.82), control: point(0.5 + side * 0.08, 0.68))
            }
        }
    }
}

/// 両端の丸い大きいボタン
struct TechoButtonStyle: ButtonStyle {
    enum Kind {
        /// 主役。1 画面に 1 つだけ
        case primary
        case outline
        /// 文字だけ。下線を引く
        case plain
    }

    var kind: Kind = .primary
    /// 紺の上に置くか
    var isOnNavy = false

    private var inkTone: TechoTone { isOnNavy ? TechoPalette.onAi : TechoPalette.ink }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(kind == .primary ? .title3.weight(.black) : .headline)
            .underline(kind == .plain)
            .multilineTextAlignment(.center)
            .foregroundStyle((kind == .primary ? TechoPalette.onShu : inkTone).color)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: kind == .primary ? 60 : 52)
            .background {
                switch kind {
                case .primary: Capsule().fill(TechoPalette.shu.color)
                case .outline: Capsule().strokeBorder((isOnNavy ? TechoPalette.onAi : TechoPalette.ai).color, lineWidth: 2.5)
                case .plain: Color.clear
                }
            }
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

/// 保存したことや、足りないことの一言
struct TechoMessage: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(TechoPalette.onAi.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(TechoPalette.ai.color, in: RoundedRectangle(cornerRadius: 20))
    }
}

extension View {
    /// 上の帯を紺にして、題名を白くする（地が紺の「買う前に」だけ）
    func techoNavigationBar() -> some View {
        toolbarBackground(TechoPalette.ai.color, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 24) {
        BagView(size: 160)
        TagCard(ground: TechoPalette.ai) { Text("マイクは有線を選ぶ").font(.title3.bold()) }
    }
    .padding(20)
    .background(TechoPalette.ai.color)
}
#endif
