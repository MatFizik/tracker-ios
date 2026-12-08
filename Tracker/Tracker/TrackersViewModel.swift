import UIKit

struct TrackerCellViewModel {
    let tracker: Tracker
    let isCompleted: Bool
    let completedDays: Int
}

// Какую заглушку показать вместо списка
enum TrackersEmptyState {
    case none
    // На выбранный день трекеров нет совсем
    case noTrackers
    // Трекеры на день есть, но поиск или фильтр ничего не оставили
    case nothingFound
}

final class TrackersViewModel {

    var onTrackersChanged: (() -> Void)?
    var onDateChanged: ((Date) -> Void)?

    private(set) var visibleCategories: [TrackerCategory] = []
    private(set) var selectedFilter: TrackerFilter = .all
    // Есть ли трекеры на выбранный день без учёта поиска и фильтра: от этого зависит кнопка «Фильтры»
    private(set) var hasTrackersForCurrentDay = false

    var isEmpty: Bool {
        visibleCategories.isEmpty
    }

    var emptyState: TrackersEmptyState {
        guard isEmpty else { return .none }
        return hasTrackersForCurrentDay ? .nothingFound : .noTrackers
    }

    private let coreDataStack: CoreDataStack
    private let trackerStore: TrackerStore
    private let categoryStore: TrackerCategoryStore
    private let recordStore: TrackerRecordStore

    private var categories: [TrackerCategory] = []
    private var completedTrackers: Set<TrackerRecord> = []
    private(set) var currentDate: Date
    private var searchText = ""

    /// - Parameter currentDate: выбранная дата. По умолчанию сегодня; в тестах передаётся фиксированная.
    init(coreDataStack: CoreDataStack, currentDate: Date = Date()) {
        self.currentDate = currentDate
        let categoryStore = TrackerCategoryStore(coreDataStack: coreDataStack)
        self.coreDataStack = coreDataStack
        self.categoryStore = categoryStore
        self.trackerStore = TrackerStore(coreDataStack: coreDataStack, categoryStore: categoryStore)
        self.recordStore = TrackerRecordStore(coreDataStack: coreDataStack)

        trackerStore.delegate = self
        categoryStore.delegate = self
        recordStore.delegate = self
        reloadFromStores()
    }

    func numberOfTrackers(inSection section: Int) -> Int {
        visibleCategories[section].trackers.count
    }

    func sectionTitle(at section: Int) -> String {
        visibleCategories[section].title
    }

    func cellViewModel(at indexPath: IndexPath) -> TrackerCellViewModel {
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        return TrackerCellViewModel(
            tracker: tracker,
            isCompleted: completedTrackers.contains(makeRecord(for: tracker.id)),
            completedDays: completedTrackers.filter { $0.trackerId == tracker.id }.count
        )
    }

    func didChangeDate(_ date: Date) {
        currentDate = date
        filterTrackers()
    }

    func didChangeSearchText(_ text: String) {
        searchText = text
        filterTrackers()
    }

    func makeFiltersViewModel() -> FiltersViewModel {
        let viewModel = FiltersViewModel(selectedFilter: selectedFilter)
        viewModel.onFilterSelected = { [weak self] filter in
            self?.didSelectFilter(filter)
        }
        return viewModel
    }

    func didTapDone(at indexPath: IndexPath) {
        guard !isFutureDate(currentDate) else { return }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        toggleCompletion(of: tracker.id)
    }

    func makeNewHabitViewModel() -> NewHabitViewModel {
        let viewModel = NewHabitViewModel(categoryStore: TrackerCategoryStore(coreDataStack: coreDataStack))
        viewModel.onTrackerSaved = { [weak self] tracker, categoryTitle in
            self?.addTracker(tracker, toCategory: categoryTitle)
        }
        return viewModel
    }

    // Тот же экран, что и для создания, но заполненный данными трекера
    func makeEditHabitViewModel(at indexPath: IndexPath) -> NewHabitViewModel {
        let category = visibleCategories[indexPath.section]
        let cellViewModel = cellViewModel(at: indexPath)
        let viewModel = NewHabitViewModel(
            categoryStore: TrackerCategoryStore(coreDataStack: coreDataStack),
            editing: TrackerToEdit(
                tracker: cellViewModel.tracker,
                categoryTitle: category.title,
                completedDays: cellViewModel.completedDays
            )
        )
        viewModel.onTrackerSaved = { [weak self] tracker, categoryTitle in
            self?.updateTracker(tracker, categoryTitle: categoryTitle)
        }
        return viewModel
    }

    func deleteTracker(at indexPath: IndexPath) {
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        do {
            try trackerStore.deleteTracker(withId: tracker.id)
        } catch {
            print("Не удалось удалить трекер: \(error)")
        }
    }

    private func reloadFromStores() {
        categories = trackerStore.categories
        completedTrackers = recordStore.records
        filterTrackers()
    }

    private func didSelectFilter(_ filter: TrackerFilter) {
        selectedFilter = filter
        // «Трекеры на сегодня» переключает календарь на сегодня и показывает все трекеры дня
        if filter == .today {
            currentDate = Date()
            onDateChanged?(currentDate)
        }
        filterTrackers()
    }

    private func filterTrackers() {
        let weekdayNumber = Calendar.current.component(.weekday, from: currentDate)
        guard let weekday = Weekday(rawValue: weekdayNumber) else { return }
        let query = searchText.trimmingCharacters(in: .whitespaces).lowercased()

        hasTrackersForCurrentDay = categories.contains { category in
            category.trackers.contains { $0.schedule.contains(weekday) }
        }

        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let matchesDate = tracker.schedule.contains(weekday)
                let matchesSearch = query.isEmpty || tracker.name.lowercased().contains(query)
                return matchesDate && matchesSearch && matchesFilter(tracker)
            }
            return trackers.isEmpty ? nil : TrackerCategory(title: category.title, trackers: trackers)
        }

        onTrackersChanged?()
    }

    private func matchesFilter(_ tracker: Tracker) -> Bool {
        let isCompleted = completedTrackers.contains(makeRecord(for: tracker.id))
        switch selectedFilter {
        case .all, .today: return true
        case .completed: return isCompleted
        case .uncompleted: return !isCompleted
        }
    }

    private func addTracker(_ tracker: Tracker, toCategory title: String) {
        do {
            try trackerStore.addNewTracker(tracker, toCategoryWithTitle: title)
        } catch {
            print("Не удалось сохранить трекер: \(error)")
        }
    }

    private func updateTracker(_ tracker: Tracker, categoryTitle: String) {
        do {
            try trackerStore.updateTracker(tracker, categoryTitle: categoryTitle)
        } catch {
            print("Не удалось обновить трекер: \(error)")
        }
    }

    private func toggleCompletion(of trackerId: UUID) {
        let record = makeRecord(for: trackerId)
        do {
            if completedTrackers.contains(record) {
                try recordStore.deleteRecord(record)
            } else {
                try recordStore.addRecord(record)
            }
        } catch {
            print("Не удалось обновить отметку: \(error)")
        }
    }

    private func makeRecord(for trackerId: UUID) -> TrackerRecord {
        TrackerRecord(trackerId: trackerId, date: Calendar.current.startOfDay(for: currentDate))
    }

    private func isFutureDate(_ date: Date) -> Bool {
        Calendar.current.compare(date, to: Date(), toGranularity: .day) == .orderedDescending
    }
}

extension TrackersViewModel: TrackerStoreDelegate {
    func trackerStoreDidUpdate(_ store: TrackerStore) {
        reloadFromStores()
    }
}

extension TrackersViewModel: TrackerCategoryStoreDelegate {
    func trackerCategoryStoreDidUpdate(_ store: TrackerCategoryStore) {
        reloadFromStores()
    }
}

extension TrackersViewModel: TrackerRecordStoreDelegate {
    func trackerRecordStoreDidUpdate(_ store: TrackerRecordStore) {
        reloadFromStores()
    }
}
