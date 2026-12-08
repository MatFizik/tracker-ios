//
//  FiltersViewModel.swift
//  Tracker
//
//  Created by Adilkhan on 07/12/26.
//

import Foundation

final class FiltersViewModel {

    var onFilterSelected: ((TrackerFilter) -> Void)?

    let filters = TrackerFilter.allCases

    private let selectedFilter: TrackerFilter

    init(selectedFilter: TrackerFilter) {
        self.selectedFilter = selectedFilter
    }

    func cellViewModel(at index: Int) -> CategoryCellViewModel {
        let filter = filters[index]
        return CategoryCellViewModel(
            title: filter.title,
            isSelected: filter == selectedFilter && filter.showsCheckmark
        )
    }

    func didSelectFilter(at index: Int) {
        onFilterSelected?(filters[index])
    }
}
