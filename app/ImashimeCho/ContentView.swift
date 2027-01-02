import SwiftData
import SwiftUI

/// 入口。3 画面をタブで行き来する（#8）。
struct ContentView: View {
    @State private var selectedTab = AppTab.initial

    var body: some View {
        TabView(selection: $selectedTab) {
            BeforeBuyingView { selectedTab = .addLesson }
                .tabItem { label(.beforeBuying) }
                .tag(AppTab.beforeBuying)

            NavigationStack { AddLessonView() }
                .tabItem { label(.addLesson) }
                .tag(AppTab.addLesson)

            NavigationStack { LessonBookView() }
                .tabItem { label(.lessonBook) }
                .tag(AppTab.lessonBook)
        }
        .tint((selectedTab.isNavy ? TechoPalette.ribbonOnAi : TechoPalette.shu).color)
        // 色は 1 組だけなので、端末の設定ではなく画面の地に合わせる。
        // 紺の「買う前に」は暗い表示にして、時計の行・キーボード・下のタブを紺になじませる
        .preferredColorScheme(selectedTab.isNavy ? .dark : .light)
    }

    private func label(_ tab: AppTab) -> some View {
        Label(tab.title, systemImage: tab.systemImage)
    }
}

private extension AppTab {
    /// 地が紺の画面か
    var isNavy: Bool { self == .beforeBuying }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
