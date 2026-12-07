//
//  Weekday+Names.swift
//  Tracker
//
//  Created by Adilkhan on 07/11/26.
//

import Foundation

extension Weekday {
    var fullName: String {
        switch self {
        case .monday: NSLocalizedString("weekday.monday", comment: "")
        case .tuesday: NSLocalizedString("weekday.tuesday", comment: "")
        case .wednesday: NSLocalizedString("weekday.wednesday", comment: "")
        case .thursday: NSLocalizedString("weekday.thursday", comment: "")
        case .friday: NSLocalizedString("weekday.friday", comment: "")
        case .saturday: NSLocalizedString("weekday.saturday", comment: "")
        case .sunday: NSLocalizedString("weekday.sunday", comment: "")
        }
    }

    var shortName: String {
        switch self {
        case .monday: NSLocalizedString("weekday.monday.short", comment: "")
        case .tuesday: NSLocalizedString("weekday.tuesday.short", comment: "")
        case .wednesday: NSLocalizedString("weekday.wednesday.short", comment: "")
        case .thursday: NSLocalizedString("weekday.thursday.short", comment: "")
        case .friday: NSLocalizedString("weekday.friday.short", comment: "")
        case .saturday: NSLocalizedString("weekday.saturday.short", comment: "")
        case .sunday: NSLocalizedString("weekday.sunday.short", comment: "")
        }
    }
}

extension Set where Element == Weekday {
    var scheduleText: String {
        if count == Weekday.allCases.count {
            return NSLocalizedString("schedule.everyDay", comment: "")
        }
        return Weekday.allCases
            .filter { contains($0) }
            .map(\.shortName)
            .joined(separator: ", ")
    }
}
