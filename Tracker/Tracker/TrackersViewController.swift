//
//  TrackersViewController.swift
//  Tracker
//
//  Created by Adilkhan on 10/10/26.
//

import UIKit

final class TrackersViewController: UIViewController {
    private enum Layout {
        static let sideInset: CGFloat = 16
        static let interitemSpacing: CGFloat = 9
        static let cellHeight: CGFloat = 148
        static let headerHeight: CGFloat = 46
        static let filtersButtonHeight: CGFloat = 50
        static let filtersButtonWidth: CGFloat = 114
        static let filtersButtonBottomInset: CGFloat = 16
    }

    private let viewModel: TrackersViewModel
    private let analyticsService = AnalyticsService()

    private let searchField: UISearchTextField = {
        let field = UISearchTextField()
        field.placeholder = L10n.Trackers.searchPlaceholder
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        collectionView.backgroundColor = .ypWhite
        collectionView.keyboardDismissMode = .onDrag
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.reuseIdentifier)
        collectionView.register(
            TrackerSectionHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerSectionHeader.reuseIdentifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        return collectionView
    }()

    private let emptyStateView: EmptyStateView = {
        let view = EmptyStateView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let filtersButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(L10n.Trackers.filtersButton, for: .normal)
        button.setTitleColor(.whiteDay, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 17)
        button.backgroundColor = .ypBlue
        button.layer.cornerRadius = 16
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private lazy var datePicker = makeDatePicker()

    init(viewModel: TrackersViewModel) {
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
        buildAppBar()
        buildView()
        bind()
        updateView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analyticsService.report(.open, screen: .main)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analyticsService.report(.close, screen: .main)
    }

    // MARK: - Binding

    private func bind() {
        viewModel.onTrackersChanged = { [weak self] in
            self?.updateView()
        }
        viewModel.onDateChanged = { [weak self] date in
            self?.datePicker.date = date
        }
    }

    private func updateView() {
        switch viewModel.emptyState {
        case .none:
            break
        case .noTrackers:
            emptyStateView.configure(text: L10n.Trackers.emptyState, image: EmptyStateView.defaultImage)
        case .nothingFound:
            emptyStateView.configure(text: L10n.Trackers.nothingFound, image: EmptyStateView.nothingFoundImage)
        }
        emptyStateView.isHidden = !viewModel.isEmpty
        collectionView.isHidden = viewModel.isEmpty
        // Кнопку прячем, только если на этот день трекеров нет вообще:
        // если их скрыл фильтр, через кнопку его нужно иметь возможность сбросить
        filtersButton.isHidden = !viewModel.hasTrackersForCurrentDay
        collectionView.reloadData()
    }

    // MARK: - UI

    private func buildAppBar() {
        navigationItem.title = L10n.Trackers.title

        let addButton = UIBarButtonItem(
            image: UIImage(systemName: SystemImageName.plus, withConfiguration: UIImage.SymbolConfiguration(weight: .semibold)),
            style: .plain,
            target: self,
            action: #selector(didTapAdd)
        )
        addButton.tintColor = .ypBlack
        navigationItem.leftBarButtonItem = addButton
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: makeDatePickerContainer())
    }

    private func buildView() {
        searchField.addTarget(self, action: #selector(didChangeSearchText), for: .editingChanged)
        filtersButton.addTarget(self, action: #selector(didTapFilters), for: .touchUpInside)
        view.addSubviews([searchField, collectionView, emptyStateView, filtersButton])

        // Отступ снизу, чтобы последние ячейки можно было прокрутить выше кнопки «Фильтры»
        collectionView.contentInset.bottom = Layout.filtersButtonHeight + Layout.filtersButtonBottomInset * 2

        NSLayoutConstraint.activate([
            searchField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 7),
            searchField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            searchField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            searchField.heightAnchor.constraint(equalToConstant: 36),

            collectionView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 10),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),

            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            emptyStateView.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16),

            filtersButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filtersButton.bottomAnchor.constraint(
                equalTo: view.safeAreaLayoutGuide.bottomAnchor,
                constant: -Layout.filtersButtonBottomInset
            ),
            filtersButton.heightAnchor.constraint(equalToConstant: Layout.filtersButtonHeight),
            filtersButton.widthAnchor.constraint(equalToConstant: Layout.filtersButtonWidth)
        ])
    }

    // По макету дата всегда на светлой плашке с тёмным текстом: сам пикер держим в светлом стиле,
    // а в тёмной теме подкладываем под него светлый фон (контейнер, в отличие от пикера, видит тёмную тему)
    private func makeDatePickerContainer() -> UIView {
        datePicker.translatesAutoresizingMaskIntoConstraints = false

        let container = UIView()
        container.backgroundColor = UIColor { traits in
            traits.userInterfaceStyle == .dark ? .ypLightGray : .clear
        }
        container.layer.cornerRadius = 8
        container.addSubview(datePicker)

        NSLayoutConstraint.activate([
            datePicker.topAnchor.constraint(equalTo: container.topAnchor),
            datePicker.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            datePicker.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            datePicker.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        return container
    }

    private func makeDatePicker() -> UIDatePicker {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .compact
        // Формат даты — по языку интерфейса приложения (ru или en)
        datePicker.locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "ru")
        datePicker.date = viewModel.currentDate
        datePicker.overrideUserInterfaceStyle = .light
        datePicker.addTarget(self, action: #selector(didChangeDate(_:)), for: .valueChanged)

        return datePicker
    }

    @objc private func didChangeDate(_ sender: UIDatePicker) {
        presentedViewController?.dismiss(animated: true)
        viewModel.didChangeDate(sender.date)
    }

    @objc private func didChangeSearchText() {
        viewModel.didChangeSearchText(searchField.text ?? "")
    }

    @objc private func didTapFilters() {
        analyticsService.report(.click, screen: .main, item: .filter)
        let filtersViewController = FiltersViewController(viewModel: viewModel.makeFiltersViewModel())
        present(filtersViewController, animated: true)
    }

    @objc private func didTapAdd() {
        analyticsService.report(.click, screen: .main, item: .addTrack)
        let newHabitViewController = NewHabitViewController(viewModel: viewModel.makeNewHabitViewModel())
        present(newHabitViewController, animated: true)
    }

    // MARK: - Context Menu Actions

    private func editTracker(at indexPath: IndexPath) {
        analyticsService.report(.click, screen: .main, item: .edit)
        let editViewController = NewHabitViewController(viewModel: viewModel.makeEditHabitViewModel(at: indexPath))
        present(editViewController, animated: true)
    }

    private func confirmDeleteTracker(at indexPath: IndexPath) {
        analyticsService.report(.click, screen: .main, item: .delete)
        let alert = UIAlertController(
            title: nil,
            message: L10n.Trackers.DeleteAlert.message,
            preferredStyle: .actionSheet
        )
        alert.addAction(UIAlertAction(title: L10n.Trackers.DeleteAlert.delete, style: .destructive) { [weak self] _ in
            self?.viewModel.deleteTracker(at: indexPath)
        })
        alert.addAction(UIAlertAction(title: L10n.Common.cancel, style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension TrackersViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        viewModel.visibleCategories.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.numberOfTrackers(inSection: section)
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.reuseIdentifier,
            for: indexPath
        ) as? TrackerCell else {
            return UICollectionViewCell()
        }

        let cellViewModel = viewModel.cellViewModel(at: indexPath)
        cell.delegate = self
        cell.configure(
            with: cellViewModel.tracker,
            isCompleted: cellViewModel.isCompleted,
            completedDays: cellViewModel.completedDays
        )
        return cell
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        guard
            kind == UICollectionView.elementKindSectionHeader,
            let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: TrackerSectionHeader.reuseIdentifier,
                for: indexPath
            ) as? TrackerSectionHeader
        else {
            return UICollectionReusableView()
        }

        header.configure(title: viewModel.sectionTitle(at: indexPath.section))
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension TrackersViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let availableWidth = collectionView.bounds.width - Layout.sideInset * 2 - Layout.interitemSpacing
        return CGSize(width: floor(availableWidth / 2), height: Layout.cellHeight)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        Layout.interitemSpacing
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 0, left: Layout.sideInset, bottom: 0, right: Layout.sideInset)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: Layout.headerHeight)
    }
}

// MARK: - UICollectionViewDelegate (контекстное меню)

extension TrackersViewController {
    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfigurationForItemsAt indexPaths: [IndexPath],
        point: CGPoint
    ) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first else { return nil }

        return UIContextMenuConfiguration(identifier: indexPath as NSIndexPath, previewProvider: nil) { [weak self] _ in
            let editAction = UIAction(title: L10n.Trackers.ContextMenu.edit) { _ in
                self?.editTracker(at: indexPath)
            }
            let deleteAction = UIAction(title: L10n.Trackers.ContextMenu.delete, attributes: .destructive) { _ in
                self?.confirmDeleteTracker(at: indexPath)
            }
            return UIMenu(children: [editAction, deleteAction])
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfiguration configuration: UIContextMenuConfiguration,
        highlightPreviewForItemAt indexPath: IndexPath
    ) -> UITargetedPreview? {
        (collectionView.cellForItem(at: indexPath) as? TrackerCell)?.contextMenuPreview
    }

    func collectionView(
        _ collectionView: UICollectionView,
        contextMenuConfiguration configuration: UIContextMenuConfiguration,
        dismissalPreviewForItemAt indexPath: IndexPath
    ) -> UITargetedPreview? {
        (collectionView.cellForItem(at: indexPath) as? TrackerCell)?.contextMenuPreview
    }
}

// MARK: - TrackerCellDelegate

extension TrackersViewController: TrackerCellDelegate {
    func trackerCellDidTapDone(_ cell: TrackerCell) {
        guard let indexPath = collectionView.indexPath(for: cell) else { return }
        analyticsService.report(.click, screen: .main, item: .track)
        viewModel.didTapDone(at: indexPath)
    }
}
