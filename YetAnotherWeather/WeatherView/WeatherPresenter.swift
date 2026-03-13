//
//  WeatherPresenter.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//
import Foundation
import Combine
import CoreLocation
import UIKit

// This presenter handles the coordination between the weather view, location service, and weather network manager.
// It manages presentation logic, user actions, and error handling.

final class WeatherPresenter: WeatherPresenterProtocol {
    // Default location for fallback (Moscow)
    private let moscowLocation: CLLocationCoordinate2D = .init(latitude: 55.7569, longitude: 37.6151)
    
    weak var view: WeatherViewProtocol?
    private let networkManager: WeatherNetworkProtocol
    private let locationService: LocationServiceProtocol
    
    private var cancellables: Set<AnyCancellable> = []

    // Initialize with dependency injection for testability and flexibility.
    // Subscribes to location authorization changes so UI responds to permission changes dynamically.
    init(view: WeatherViewProtocol,
         networkManager: WeatherNetworkProtocol = WeatherNetworkManager(),
         locationService: LocationServiceProtocol = LocationService()) {
        self.view = view
        self.networkManager = networkManager
        self.locationService = locationService
        
        // Subscribe to authorization status changes.
        locationService
            .authorizationStatus
            .dropFirst()
            .sink { status in
                switch status {
                case .authorizedAlways, .authorizedWhenInUse:
                    self.view?.hideRequestLocationButton()
                    // On permission granted, try to load weather.
                    Task {
                        await self.loadWeather()
                    }
                default:
                    Task {
                        await self.loadWeather()
                    }
                    // On denied/restricted, show error and location retry button.
                    self.view?.displayError("Insufficient location permissions")
                    self.view?.displayRequestLocationButton()
                }
            }
            .store(in: &cancellables)
    }
    
    // Loads weather for the current or fallback location.
    // Handles UI loading, presenting weather, and errors.
    private func loadWeather() async {
        await MainActor.run {
            self.view?.showLoading()
            self.view?.hideError()
            self.view?.hideTryAgainButton()
        }
        // Try getting user's current location; fallback to default if unavailable.
        let coordinates = (try? await locationService.requestCurrentLocation()) ?? moscowLocation
            
        do {
            // Fetch weather data for determined coordinates.
            let weather = try await networkManager.loadWeatherForDays(coordinates: coordinates, days: 3)
            await MainActor.run {
                self.view?.hideLoading()
                self.view?.displayWeather(weather)
            }
        } catch {
            // Show error if network or parsing fails.
            await MainActor.run {
                self.view?.displayTryAgainButton()
                self.view?.hideLoading()
                self.view?.displayError("Failed to get the weather")
            }
        }
    }

    // Called by the view when it finishes loading; requests location permissions.
    func viewDidLoad() {
        self.locationService.requestLocationAuthorization()
    }

    // Called by the view when user taps the request location button.
    // Shows settings if denied, otherwise requests authorization.
    func requestLocationAgainTapped() {
        if self.locationService.authorizationStatus.value == .denied {
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        } else {
            locationService.requestLocationAuthorization()
        }
    }
    
    func tryAgainTapped() {
        Task {
            await self.loadWeather()
        }
    }
}
