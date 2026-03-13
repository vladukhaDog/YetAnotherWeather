//
//  ViewController.swift
//  YetAnotherWeather
//
//  Created by vladukha on 20.02.2026.
//

import UIKit
import CoreLocation

nonisolated
enum Section: Hashable, Sendable { case main }

final class WeatherViewController: UIViewController, WeatherViewProtocol {

    // MARK: - Dependencies


    private var presenter: WeatherPresenterProtocol!

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let activityIndicator = UIActivityIndicatorView(style: .large)

    private let locationLabel = UILabel()
    private let temperatureLabel = UILabel()
    private let detailsLabel = UILabel()

    private let hourlyCollectionView: UICollectionView
    private var hourlyDataSource: UICollectionViewDiffableDataSource<Section, HourForecast>!

    private let dailyStackView = UIStackView()
    
    private let errorLabel = UILabel()
    private let requestLocationButton = UIButton(type: .system)
    private let tryAgainButton = UIButton(type: .system)

    // MARK: - Init

    init() {
        let layout = WeatherViewController.makeHourlyLayout()
        self.hourlyCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        super.init(nibName: nil, bundle: nil)
        self.presenter = WeatherPresenter(view: self)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupUI()
        setupConstraints()
        presenter.viewDidLoad()
    }

    // MARK: - WeatherViewProtocol
    
    func displayRequestLocationButton() {
        requestLocationButton.isHidden = false
    }
    
    func hideRequestLocationButton() {
        requestLocationButton.isHidden = true
    }
    
    func displayTryAgainButton() {
        tryAgainButton.isHidden = false
    }
    
    func hideTryAgainButton() {
        tryAgainButton.isHidden = true
    }
    
    func showLoading() {
        activityIndicator.startAnimating()
    }

    func hideLoading() {
        activityIndicator.stopAnimating()
        activityIndicator.removeFromSuperview()
    }

    func displayWeather(_ weather: WeatherByLocation) {
        UIView.animate(withDuration: 0.4) {
            self.locationLabel.text = weather.location.name
            self.temperatureLabel.text = "\(Int(weather.current.temp_c))°"
            self.detailsLabel.text =
            """
            Feels like \(Int(weather.current.feelslike_c))°
            Humidity \(weather.current.humidity)%
            """

            var snapshot = NSDiffableDataSourceSnapshot<Section, HourForecast>()
            snapshot.appendSections([.main])
            if let hours = weather.forecast?.forecastday.first?.hour {
                snapshot.appendItems(hours, toSection: .main)
            }
            self.hourlyDataSource.apply(snapshot, animatingDifferences: true)

            self.buildDailyForecast(weather)

            self.locationLabel.alpha = 1
            self.temperatureLabel.alpha = 1
            self.detailsLabel.alpha = 1
            self.hourlyCollectionView.alpha = 1
            self.dailyStackView.alpha = 1
        }
    }

    func displayError(_ message: String) {
        errorLabel.isHidden = false
        errorLabel.text = message
    }
    
    func hideError() {
        errorLabel.isHidden = true
        errorLabel.text = nil
    }
    
    @objc private func requestLocationButtonTapped() {
        presenter.requestLocationAgainTapped()
    }
    
    @objc private func tryAgainButtonTapped() {
        presenter.tryAgainTapped()
    }
}


// MARK: UI Setup
private extension WeatherViewController {

    func setupUI() {
        view.backgroundColor = .init(red: 0.1, green: 0.1, blue: 0.2, alpha: 1)
        // Scroll
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        contentStack.axis = .vertical
        contentStack.spacing = 24
        contentStack.alignment = .center
        contentStack.alignment = .fill

        // Activity Indicator
        view.addSubview(activityIndicator)

        // Location
        locationLabel.font = .systemFont(ofSize: 22, weight: .medium)
        locationLabel.textAlignment = .center

        // Temperature
        temperatureLabel.font = .systemFont(ofSize: 64, weight: .thin)
        temperatureLabel.textAlignment = .center
        
        // Details
        detailsLabel.font = .systemFont(ofSize: 16)
        detailsLabel.textColor = .secondaryLabel
        detailsLabel.textAlignment = .center
        detailsLabel.numberOfLines = 0
        detailsLabel.textAlignment = .center

        // Hourly
        hourlyCollectionView.backgroundColor = .clear
        hourlyCollectionView.showsHorizontalScrollIndicator = false
        hourlyCollectionView.bouncesVertically = false
        hourlyCollectionView.backgroundColor = .lightGray.withAlphaComponent(0.3)
        hourlyCollectionView.layer.cornerRadius = 16
        hourlyCollectionView.register(
            HourlyCell.self,
            forCellWithReuseIdentifier: HourlyCell.reuseID
        )
        
        hourlyDataSource = UICollectionViewDiffableDataSource<Section, HourForecast>(collectionView: hourlyCollectionView) { (collectionView: UICollectionView, indexPath: IndexPath, hour: HourForecast) -> UICollectionViewCell in
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: HourlyCell.reuseID, for: indexPath) as! HourlyCell
            cell.configure(hour: hour)
            return cell
        }

        // Daily
        dailyStackView.axis = .vertical
        dailyStackView.spacing = 12
        
        locationLabel.alpha = 0
        temperatureLabel.alpha = 0
        detailsLabel.alpha = 0
        hourlyCollectionView.alpha = 0
        dailyStackView.alpha = 0

        // Assemble
        contentStack.addArrangedSubview(locationLabel)
        contentStack.addArrangedSubview(temperatureLabel)
        contentStack.addArrangedSubview(detailsLabel)
        contentStack.addArrangedSubview(hourlyCollectionView)
        contentStack.addArrangedSubview(dailyStackView)
        contentStack.addArrangedSubview(errorLabel)
        contentStack.addArrangedSubview(requestLocationButton)
        
        errorLabel.textColor = .systemRed
        errorLabel.font = .systemFont(ofSize: 16, weight: .medium)
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center
        errorLabel.isHidden = true

        requestLocationButton.setTitle("Request Location", for: .normal)
        requestLocationButton.isHidden = true
        requestLocationButton.addTarget(self, action: #selector(requestLocationButtonTapped), for: .touchUpInside)
        
        tryAgainButton.setTitle("Try again", for: .normal)
        tryAgainButton.isHidden = true
        tryAgainButton.addTarget(self, action: #selector(tryAgainButtonTapped), for: .touchUpInside)
        contentStack.addArrangedSubview(tryAgainButton)
    }
}

// MARK: UI Layout
private extension WeatherViewController {

    func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        hourlyCollectionView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -50),

            hourlyCollectionView.heightAnchor.constraint(equalToConstant: 60),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
}


// MARK: Dayly forecase builder
private extension WeatherViewController {

    func buildDailyForecast(_ weather: WeatherByLocation) {

        dailyStackView.arrangedSubviews.forEach {
            $0.removeFromSuperview()
        }

        for day in weather.forecast?.forecastday.prefix(3) ?? [] {
         
            let dayString = day.date.toDate(format: "yyyy-MM-dd").toString(format: "EEE")
            
            let leadingLabel = UILabel()
            leadingLabel.font = .systemFont(ofSize: 20)
            leadingLabel.text = dayString

            let trailingLabel = UILabel()
            trailingLabel.font = .systemFont(ofSize: 16, weight: .medium)
            trailingLabel.textAlignment = .right
            trailingLabel.text = "\(Int(day.day.mintemp_c))°  -  \(Int(day.day.maxtemp_c))°"

            let spacer = UIView()

            let stack = UIStackView(arrangedSubviews: [
                leadingLabel,
                spacer,
                trailingLabel
            ])

            stack.axis = .horizontal
            stack.alignment = .center
            stack.spacing = 8
            stack.translatesAutoresizingMaskIntoConstraints = false

            // Make spacer expand
            spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            spacer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

            leadingLabel.setContentHuggingPriority(.required, for: .horizontal)
            trailingLabel.setContentHuggingPriority(.required, for: .horizontal)
            dailyStackView.addArrangedSubview(stack)
        }
    }
}

extension WeatherViewController {
    static func makeHourlyLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(widthDimension: .absolute(60), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(60), heightDimension: .absolute(60))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous
        section.interGroupSpacing = 8
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        return UICollectionViewCompositionalLayout(section: section)
    }
}
