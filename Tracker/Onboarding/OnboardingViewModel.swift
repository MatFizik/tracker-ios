import Foundation

struct OnboardingPage {
    let imageName: String
    let text: String
}

final class OnboardingViewModel {

    var onFinish: (() -> Void)?

    let pages = [
        OnboardingPage(imageName: "onboarding_blue", text: NSLocalizedString("onboarding.page1.text", comment: "")),
        OnboardingPage(imageName: "onboarding_red", text: NSLocalizedString("onboarding.page2.text", comment: ""))
    ]

    private let storage: OnboardingStorage

    init(storage: OnboardingStorage) {
        self.storage = storage
    }

    func didTapFinish() {
        storage.isOnboardingShown = true
        onFinish?()
    }
}
