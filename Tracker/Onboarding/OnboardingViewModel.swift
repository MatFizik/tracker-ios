import Foundation

struct OnboardingPage {
    let imageName: String
    let text: String
}

final class OnboardingViewModel {

    var onFinish: (() -> Void)?

    let pages = [
        OnboardingPage(imageName: "onboarding_blue", text: L10n.Onboarding.Page1.text),
        OnboardingPage(imageName: "onboarding_red", text: L10n.Onboarding.Page2.text)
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
