//
//  EmptyStateView.swift
//  Tracker
//
//  Created by Adilkhan on 07/11/26.
//

import UIKit

final class EmptyStateView: UIView {

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .ypBlack
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    init(text: String = L10n.Trackers.emptyState, image: UIImage = EmptyStateView.defaultImage) {
        super.init(frame: .zero)
        configure(text: text, image: image)
        setupLayout()
    }

    static var defaultImage: UIImage {
        UIImage.emoji("💫", fontSize: 70).grayscaled()
    }

    static var nothingFoundImage: UIImage {
        UIImage.emoji("🧐", fontSize: 70)
    }

    func configure(text: String, image: UIImage) {
        titleLabel.text = text
        imageView.image = image
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    private func setupLayout() {
        addSubviews([imageView, titleLabel])

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.widthAnchor.constraint(equalToConstant: 80),
            imageView.heightAnchor.constraint(equalToConstant: 80),

            titleLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
