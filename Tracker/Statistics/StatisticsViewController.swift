//
//  StatisticsViewController.swift
//  Tracker
//
//  Created by Adilkhan on 21/10/26.
//

import UIKit

final class StatisticsViewController: UIViewController {

    private let viewModel: StatisticsViewModel

    private let completedTrackersCard: StatisticsCardView = {
        let card = StatisticsCardView(title: L10n.Statistics.completedTrackers)
        card.translatesAutoresizingMaskIntoConstraints = false
        return card
    }()

    private let emptyStateView: EmptyStateView = {
        let view = EmptyStateView(
            text: L10n.Statistics.emptyState,
            image: UIImage.emoji("😢", fontSize: 70)
        )
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    init(viewModel: StatisticsViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        navigationItem.title = L10n.Statistics.title
        setupLayout()
        bind()
        updateView()
    }

    private func setupLayout() {
        view.addSubviews([completedTrackersCard, emptyStateView])

        NSLayoutConstraint.activate([
            completedTrackersCard.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 77),
            completedTrackersCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            completedTrackersCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            completedTrackersCard.heightAnchor.constraint(equalToConstant: 90),

            emptyStateView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func bind() {
        viewModel.onStatisticsChanged = { [weak self] in
            self?.updateView()
        }
    }

    private func updateView() {
        completedTrackersCard.configure(value: viewModel.completedTrackersCount)
        completedTrackersCard.isHidden = viewModel.isEmpty
        emptyStateView.isHidden = !viewModel.isEmpty
    }
}
