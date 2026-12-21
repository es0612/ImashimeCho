import SwiftData
import SwiftUI
import XCTest
@testable import ImashimeCho

/// 一時の確認用（PR #7 の画面のスクショ。リポには入れない）
@MainActor
final class ZZSimCheckTests: XCTestCase {
    private func make() throws -> ModelContainer {
        let container = try ModelContainer(for: Lesson.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        LessonSample.insert(into: container.mainContext)
        return container
    }

    func test01_twoHits() throws {
        SimSnapshot.capture("ima-01-2hits", in: self, BeforeBuyingView(initialInput: "Bluetooth のピンマイク").modelContainer(try make()))
    }

    func test02_noMatch() throws {
        SimSnapshot.capture("ima-02-nomatch", in: self, BeforeBuyingView(initialInput: "ゲーミングチェア").modelContainer(try make()))
    }

    func test03_empty() throws {
        SimSnapshot.capture("ima-03-empty", in: self, BeforeBuyingView().modelContainer(try make()))
    }

    func test04_xxxl() throws {
        SimSnapshot.capture("ima-04-xxxl", in: self, BeforeBuyingView(initialInput: "スタンドマイク")
            .environment(\.dynamicTypeSize, .xxxLarge).modelContainer(try make()))
    }

    func test05_accessibilityXL() throws {
        SimSnapshot.capture("ima-05-ax3", in: self, BeforeBuyingView(initialInput: "スタンドマイク")
            .environment(\.dynamicTypeSize, .accessibility3).modelContainer(try make()))
    }
}
