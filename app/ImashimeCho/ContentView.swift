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
        .tint(TechoPalette.shu.color)
        // 色は明るい表示の 1 組だけなので、ダークモードの端末でも明るく出す
        .preferredColorScheme(.light)
    }

    private func label(_ tab: AppTab) -> some View {
        Label(tab.title, systemImage: tab.systemImage)
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
