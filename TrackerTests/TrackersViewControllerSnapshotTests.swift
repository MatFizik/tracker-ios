//
//  TrackersViewControllerSnapshotTests.swift
//  TrackerTests
//
//  Created by Adilkhan on 07/12/26.
//

import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackersViewControllerSnapshotTests: XCTestCase {

    // MARK: - Fixtures

    // Фиксированная дата: иначе в пикере каждый день была бы новая дата и снимок перестал бы совпадать
    private let fixedDate: Date = {
        var components = DateComponents()
        components.year = 2026
        components.month = 12
        components.day = 7
        components.hour = 12
        return Calendar.current.date(from: components) ?? Date()
    }()

    private let tracker = Tracker(
        id: UUID(uuidString: "6F1C1E2A-3B4D-4E5F-8A9B-0C1D2E3F4A5B") ?? UUID(),
        name: "Поливать растения",
        color: UIColor(hex: "#33CF69"),
        emoji: "🌺",
        schedule: Set(Weekday.allCases)
    )

    // MARK: - Tests

    func testEmptyState() {
        // Хранилище в памяти: тест не видит и не трогает данные приложения
        let controller = makeController(coreDataStack: CoreDataStack(inMemory: true))

        assertSnapshot(of: controller, as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .light)))
    }

    func testEmptyStateDark() {
        let controller = makeController(coreDataStack: CoreDataStack(inMemory: true))

        assertSnapshot(of: controller, as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .dark)))
    }

    func testTrackerCompletedToday() throws {
        let controller = makeController(coreDataStack: try makeStackWithCompletedTracker())

        assertSnapshot(of: controller, as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .light)))
    }

    func testTrackerCompletedTodayDark() throws {
        let controller = makeController(coreDataStack: try makeStackWithCompletedTracker())

        assertSnapshot(of: controller, as: .image(on: .iPhone13, traits: .init(userInterfaceStyle: .dark)))
    }

    // MARK: - Helpers

    // Хранилище с одним трекером, выполненным в день fixedDate
    private func makeStackWithCompletedTracker() throws -> CoreDataStack {
        let coreDataStack = CoreDataStack(inMemory: true)
        let categoryStore = TrackerCategoryStore(coreDataStack: coreDataStack)
        let trackerStore = TrackerStore(coreDataStack: coreDataStack, categoryStore: categoryStore)
        let recordStore = TrackerRecordStore(coreDataStack: coreDataStack)
        try trackerStore.addNewTracker(tracker, toCategoryWithTitle: "Домашний уют")
        try recordStore.addRecord(
            TrackerRecord(trackerId: tracker.id, date: Calendar.current.startOfDay(for: fixedDate))
        )
        return coreDataStack
    }

    // Экран трекеров в навигационном контроллере, как в приложении: с большим заголовком, кнопкой «+» и датой
    private func makeController(coreDataStack: CoreDataStack) -> UIViewController {
        let viewModel = TrackersViewModel(coreDataStack: coreDataStack, currentDate: fixedDate)
        let navigationController = UINavigationController(
            rootViewController: TrackersViewController(viewModel: viewModel)
        )
        navigationController.navigationBar.prefersLargeTitles = true
        return navigationController
    }
}
