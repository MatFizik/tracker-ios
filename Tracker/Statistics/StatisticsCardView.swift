//
//  StatisticsCardView.swift
//  Tracker
//
//  Created by Adilkhan on 07/12/26.
//

import UIKit

// Карточка статистики: число и подпись в рамке с градиентом
final class StatisticsCardView: UIView {

    private enum Layout {
        static let cornerRadius: CGFloat = 16
        static let borderWidth: CGFloat = 1
        static let inset: CGFloat = 12
    }

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 34, weight: .bold)
        label.textColor = .ypBlack
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .ypBlack
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(hex: "#FD4C49").cgColor,
            UIColor(hex: "#46E69D").cgColor,
            UIColor(hex: "#007BFA").cgColor
        ]
        layer.startPoint = CGPoint(x: 0, y: 0.5)
        layer.endPoint = CGPoint(x: 1, y: 0.5)
        return layer
    }()

    // Маска оставляет от градиента только контур — получается рамка
    private let borderMaskLayer: CAShapeLayer = {
        let layer = CAShapeLayer()
        layer.lineWidth = Layout.borderWidth
        layer.fillColor = UIColor.clear.cgColor
        layer.strokeColor = UIColor.black.cgColor
        return layer
    }()

    init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        gradientLayer.mask = borderMaskLayer
        layer.addSublayer(gradientLayer)
        setupLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        // Линия рисуется по центру пути, поэтому сдвигаем путь на половину толщины внутрь
        let inset = Layout.borderWidth / 2
        borderMaskLayer.path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: inset, dy: inset),
            cornerRadius: Layout.cornerRadius
        ).cgPath
    }

    func configure(value: Int) {
        valueLabel.text = String(value)
    }

    private func setupLayout() {
        addSubviews([valueLabel, titleLabel])

        NSLayoutConstraint.activate([
            valueLabel.topAnchor.constraint(equalTo: topAnchor, constant: Layout.inset),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Layout.inset),
            valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Layout.inset),

            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 7),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Layout.inset),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -Layout.inset),
            titleLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -Layout.inset)
        ])
    }
}
