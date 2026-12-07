import UIKit

// Данные трекера, который открыли на редактирование
struct TrackerToEdit {
    let tracker: Tracker
    let categoryTitle: String
    let completedDays: Int
}

final class NewHabitViewModel {

    var onStateChanged: (() -> Void)?
    var onTrackerSaved: ((Tracker, String) -> Void)?

    let emojis = TrackerPalette.emojis
    let colors = TrackerPalette.colors

    private(set) var categoryTitle: String?
    private(set) var selectedEmojiIndex: Int?
    private(set) var selectedColorIndex: Int?
    private(set) var name = ""

    var isEditing: Bool {
        editing != nil
    }

    var title: String {
        isEditing ? L10n.NewHabit.editTitle : L10n.NewHabit.title
    }

    var saveButtonTitle: String {
        isEditing ? L10n.Common.save : L10n.Common.create
    }

    // Счётчик выполненных дней показываем только при редактировании
    var completedDaysText: String? {
        editing.map { L10n.TrackerCell.daysCount($0.completedDays) }
    }

    var scheduleText: String? {
        schedule.isEmpty ? nil : schedule.scheduleText
    }

    var isSaveEnabled: Bool {
        !trimmedName.isEmpty
            && categoryTitle != nil
            && !schedule.isEmpty
            && selectedEmojiIndex != nil
            && selectedColorIndex != nil
    }

    private let categoryStore: TrackerCategoryStore
    private let editing: TrackerToEdit?
    private var schedule: Set<Weekday> = []

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// - Parameter editing: трекер для редактирования; `nil` — создание нового
    init(categoryStore: TrackerCategoryStore, editing: TrackerToEdit? = nil) {
        self.categoryStore = categoryStore
        self.editing = editing

        if let editing {
            let tracker = editing.tracker
            name = tracker.name
            categoryTitle = editing.categoryTitle
            schedule = tracker.schedule
            selectedEmojiIndex = emojis.firstIndex(of: tracker.emoji)
            selectedColorIndex = colors.firstIndex { $0.hexString == tracker.color.hexString }
        }
    }

    func didChangeName(_ name: String) {
        self.name = name
        onStateChanged?()
    }

    func didSelectEmoji(at index: Int) {
        selectedEmojiIndex = index
        onStateChanged?()
    }

    func didSelectColor(at index: Int) {
        selectedColorIndex = index
        onStateChanged?()
    }

    func makeCategoryListViewModel() -> CategoryListViewModel {
        let viewModel = CategoryListViewModel(categoryStore: categoryStore, selectedCategoryTitle: categoryTitle)
        viewModel.onCategorySelected = { [weak self] title in
            self?.categoryTitle = title
            self?.onStateChanged?()
        }
        return viewModel
    }

    func makeScheduleViewModel() -> ScheduleViewModel {
        let viewModel = ScheduleViewModel(selectedDays: schedule)
        viewModel.onDone = { [weak self] days in
            self?.schedule = days
            self?.onStateChanged?()
        }
        return viewModel
    }

    func saveTracker() {
        guard
            isSaveEnabled,
            let categoryTitle,
            let emojiIndex = selectedEmojiIndex,
            let colorIndex = selectedColorIndex
        else { return }

        let tracker = Tracker(
            // При редактировании id сохраняем, чтобы не потерять отметки трекера
            id: editing?.tracker.id ?? UUID(),
            name: trimmedName,
            color: colors[colorIndex],
            emoji: emojis[emojiIndex],
            schedule: schedule
        )
        onTrackerSaved?(tracker, categoryTitle)
    }
}
