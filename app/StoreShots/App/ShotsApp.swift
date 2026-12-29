import SwiftData
import SwiftUI

/// ストア用の画像を撮るときだけ使う入口（`app/screenshots.yml`）。配信するアプリには入らない。
/// 画面は本物の `ContentView` で、見本をメモリの中だけに入れる。
@main
struct ShotsApp: App {
    private let container: ModelContainer
    private let keyboard = KeyboardCloser()

    init() {
        do {
            container = try ModelContainer(
                for: Lesson.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            if !ProcessInfo.processInfo.arguments.contains("-NoSample") {
                try ShotsSample.insert(into: container.mainContext, now: .now)
            }
        } catch {
            fatalError("見本を入れられない: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}

/// 打ち終わって 3 秒たったらキーボードを閉じる（画面の下半分が隠れたまま写らないように）
@MainActor
private final class KeyboardCloser {
    private var pending: Task<Void, Never>?

    init() {
        for name in [UITextField.textDidChangeNotification, UITextView.textDidChangeNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.schedule() }
            }
        }
    }

    private func schedule() {
        pending?.cancel()
        pending = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

/// 見本（中身は架空）
@MainActor
private enum ShotsSample {
    static func insert(into context: ModelContext, now: Date) throws {
        let samples: [(item: String, what: String, rule: String, words: [String], kept: Int, broke: Int, monthsAgo: Int)] = [
            ("ワイヤレスのピンマイク", "声がこもって、聞き返された", "マイクは有線を選ぶ", ["マイク", "ワイヤレス"], 3, 1, 1),
            ("大きいスタンドマイク", "机に置けず、しまったまま", "置き場所の幅を測ってから買う", ["マイク", "スタンド", "机"], 2, 0, 2),
            ("安さで決めた上着", "2 回着て、出番がなくなった", "手持ちの服 3 着と合うか、先に考える", ["上着", "服"], 5, 1, 4),
            ("まとめ買いのお菓子", "食べきれずに余った", "1 週間で食べる分だけ買う", ["お菓子", "まとめ買い"], 4, 2, 5),
        ]
        for sample in samples {
            context.insert(Lesson(
                item: sample.item, whatHappened: sample.what, rule: sample.rule, triggerWords: sample.words,
                keptCount: sample.kept, brokeCount: sample.broke,
                createdAt: Calendar.current.date(byAdding: .month, value: -sample.monthsAgo, to: now) ?? now
            ))
        }
        try context.save()
    }
}
