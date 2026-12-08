//
//  FiltersViewController.swift
//  Tracker
//
//  Created by Adilkhan on 07/12/26.
//

import UIKit

final class FiltersViewController: UIViewController {

    private enum Layout {
        static let titleFontSize: CGFloat = 16
        static let titleTopInset: CGFloat = 27
        static let tableTopSpacing: CGFloat = 38
        static let horizontalInset: CGFloat = 16
        static let rowHeight: CGFloat = 75
    }

    private let viewModel: FiltersViewModel

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = L10n.Filters.title
        label.font = .systemFont(ofSize: Layout.titleFontSize, weight: .medium)
        label.textColor = .blackDay
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        // Ячейка категории подходит и здесь: название и синяя галочка выбора
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = Layout.rowHeight
        tableView.isScrollEnabled = false
        tableView.backgroundColor = .clear
        tableView.separatorColor = UIColor.ypGray
        tableView.tableFooterView = UIView()
        tableView.sectionHeaderTopPadding = 0
        tableView.translatesAutoresizingMaskIntoConstraints = false
        return tableView
    }()

    init(viewModel: FiltersViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .whiteDay
        setupLayout()
    }

    private func setupLayout() {
        view.addSubviews([titleLabel, tableView])

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: Layout.titleTopInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Layout.tableTopSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.horizontalInset),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.horizontalInset),
            tableView.heightAnchor.constraint(equalToConstant: Layout.rowHeight * CGFloat(viewModel.filters.count))
        ])
    }
}

// MARK: - UITableViewDataSource

extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.filters.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.reuseIdentifier,
            for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }

        cell.configure(with: viewModel.cellViewModel(at: indexPath.row))
        return cell
    }
}

// MARK: - UITableViewDelegate

extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.applyGroupedStyle(at: indexPath, in: tableView)
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.didSelectFilter(at: indexPath.row)
        dismiss(animated: true)
    }
}
