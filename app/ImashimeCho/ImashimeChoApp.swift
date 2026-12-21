import SwiftData
import SwiftUI

@main
struct ImashimeChoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // 戒めは端末の中だけに置く（通信・アカウントなし）
        .modelContainer(for: Lesson.self)
    }
}
