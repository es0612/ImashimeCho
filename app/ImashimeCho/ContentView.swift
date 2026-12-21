import SwiftUI

struct ContentView: View {
    var body: some View {
        BeforeBuyingView()
    }
}

#if DEBUG
#Preview {
    ContentView()
        .modelContainer(for: Lesson.self, inMemory: true)
}
#endif
