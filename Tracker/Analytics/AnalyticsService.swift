import AppMetricaCore
import os

enum AnalyticsEvent: String {
    case open
    case close
    case click
}

enum AnalyticsScreen: String {
    case main = "Main"
}

// Элемент, на который нажали (только для события click)
enum AnalyticsItem: String {
    case addTrack = "add_track"
    case track
    case filter
    case edit
    case delete
}

final class AnalyticsService {

    private static let apiKey = "fb203fe8-f905-422e-ba53-7fb7b828922c"

    private static var isActivated = false

    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "Tracker",
        category: "Analytics"
    )

    static func activate() {
        guard let configuration = AppMetricaConfiguration(apiKey: apiKey) else {
            logger.warning("AppMetrica не активирована: не задан API-ключ")
            return
        }
        #if DEBUG
        configuration.areLogsEnabled = true
        #endif
        AppMetrica.activate(with: configuration)
        isActivated = true
    }

    func report(_ event: AnalyticsEvent, screen: AnalyticsScreen, item: AnalyticsItem? = nil) {
        var parameters = ["event": event.rawValue, "screen": screen.rawValue]
        if let item {
            parameters["item"] = item.rawValue
        }

        let description = ["event", "screen", "item"]
            .compactMap { key in parameters[key].map { "\(key)=\($0)" } }
            .joined(separator: " ")
        Self.logger.info("Analytics event: \(description, privacy: .public)")

        guard Self.isActivated else { return }
        AppMetrica.reportEvent(name: "ui_event", parameters: parameters) { error in
            Self.logger.error("AppMetrica: ошибка отправки события: \(error.localizedDescription, privacy: .public)")
        }
    }
}
