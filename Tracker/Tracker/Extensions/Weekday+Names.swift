//
//  Weekday+Names.swift
//  Tracker
//
//  Created by Adilkhan on 07/11/26.
//

extension Weekday {
    var fullName: String {
        switch self {
        case .monday: L10n.Weekday.monday
        case .tuesday: L10n.Weekday.tuesday
        case .wednesday: L10n.Weekday.wednesday
        case .thursday: L10n.Weekday.thursday
        case .friday: L10n.Weekday.friday
        case .saturday: L10n.Weekday.saturday
        case .sunday: L10n.Weekday.sunday
        }
    }

    var shortName: String {
        switch self {
        case .monday: L10n.Weekday.Monday.short
        case .tuesday: L10n.Weekday.Tuesday.short
        case .wednesday: L10n.Weekday.Wednesday.short
        case .thursday: L10n.Weekday.Thursday.short
        case .friday: L10n.Weekday.Friday.short
        case .saturday: L10n.Weekday.Saturday.short
        case .sunday: L10n.Weekday.Sunday.short
        }
    }
}

extension Set where Element == Weekday {
    var scheduleText: String {
        if count == Weekday.allCases.count {
            return L10n.Schedule.everyDay
        }
        return Weekday.allCases
            .filter { contains($0) }
            .map(\.shortName)
            .joined(separator: ", ")
    }
}
