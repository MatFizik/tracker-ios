//
//  TrackerFilter.swift
//  Tracker
//
//  Created by Adilkhan on 07/12/26.
//

import Foundation

enum TrackerFilter: CaseIterable {
    case all
    case today
    case completed
    case uncompleted

    var title: String {
        switch self {
        case .all: L10n.Filters.all
        case .today: L10n.Filters.today
        case .completed: L10n.Filters.completed
        case .uncompleted: L10n.Filters.uncompleted
        }
    }

    // Галочку показываем только у «Завершённых» и «Незавершённых»:
    // «Все трекеры» и «Трекеры на сегодня» — это сброс фильтра, а не постоянный выбор
    var showsCheckmark: Bool {
        switch self {
        case .all, .today: false
        case .completed, .uncompleted: true
        }
    }
}
