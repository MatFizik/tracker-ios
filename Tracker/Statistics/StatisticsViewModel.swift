//
//  StatisticsViewModel.swift
//  Tracker
//
//  Created by Adilkhan on 07/12/26.
//

import Foundation

final class StatisticsViewModel {

    var onStatisticsChanged: (() -> Void)?

    private(set) var completedTrackersCount = 0

    // Заглушку показываем, пока не выполнен ни один трекер
    var isEmpty: Bool {
        completedTrackersCount == 0
    }

    private let recordStore: TrackerRecordStore

    init(coreDataStack: CoreDataStack) {
        recordStore = TrackerRecordStore(coreDataStack: coreDataStack)
        recordStore.delegate = self
        reload()
    }

    private func reload() {
        // Каждая отметка — один выполненный трекер в конкретный день
        completedTrackersCount = recordStore.records.count
        onStatisticsChanged?()
    }
}

// MARK: - TrackerRecordStoreDelegate

extension StatisticsViewModel: TrackerRecordStoreDelegate {
    func trackerRecordStoreDidUpdate(_ store: TrackerRecordStore) {
        reload()
    }
}
