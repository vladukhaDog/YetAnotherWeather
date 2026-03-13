//
//  HourlyCell.swift
//  YetAnotherWeather
//
//  Created by vladukha on 20.02.2026.
//
import UIKit

final class HourlyCell: UICollectionViewCell {

    static let reuseID = "HourlyCell"

    private let timeLabel = UILabel()
    private let tempLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        let stack = UIStackView(arrangedSubviews: [timeLabel, tempLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 4

        contentView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])

        timeLabel.font = .systemFont(ofSize: 12)
        tempLabel.font = .systemFont(ofSize: 16, weight: .medium)
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(hour: HourForecast) {
        let date = hour.time.toDate(format: "yyyy-MM-dd hh:mm")
        timeLabel.text = date.toString(format: "hh")
        tempLabel.text = "\(Int(hour.temp_c))°"
    }
}
