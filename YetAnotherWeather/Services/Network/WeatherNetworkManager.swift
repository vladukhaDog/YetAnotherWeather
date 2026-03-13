//
//  WeatherNetworkManager.swift
//  YetAnotherWeather
//
//  Created by vladukha on 20.02.2026.
//


import Foundation
import CoreLocation

final class WeatherNetworkManager: WeatherNetworkProtocol {
    private let jsonDecoder: JSONDecoder = JSONDecoder()
    // MARK: - Properties

    private let apiKey = "fa8b3df74d4042b9aa7135114252304"
    private let baseURL = "https://api.weatherapi.com/v1/forecast.json"

    // MARK: - Public API

    /// Loads current weather for given coordinates
    func loadCurrentWeather(
        coordinates: CLLocationCoordinate2D
    ) async throws -> WeatherByLocation {

        let url = try makeURL(
            coordinates: coordinates,
            days: nil
        )

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }

        return try jsonDecoder.decode(
            WeatherByLocation.self,
            from: data
        )
    }

    /// Loads forecast and returns one WeatherByLocation with forecast populated
    func loadWeatherForDays(
        coordinates: CLLocationCoordinate2D,
        days: Int
    ) async throws -> WeatherByLocation {

        let url = try makeURL(
            coordinates: coordinates,
            days: days
        )

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }

        return try jsonDecoder.decode(
            WeatherByLocation.self,
            from: data
        )
    }

    // MARK: - Private

    private func makeURL(
        coordinates: CLLocationCoordinate2D,
        days: Int?
    ) throws -> URL {
        
        guard var components = URLComponents(string: baseURL) else {
            throw URLError.init(.badURL)
        }
        var queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(
                name: "q",
                value: "\(coordinates.latitude),\(coordinates.longitude)"
            )
        ]
        
        if let days {
            queryItems.append(
                URLQueryItem(name: "days", value: String(days))
            )
        }
        
        components.queryItems = queryItems
        if let url = components.url {
            return url
        } else {
            throw URLError.init(.badURL)
        }
    }

}
