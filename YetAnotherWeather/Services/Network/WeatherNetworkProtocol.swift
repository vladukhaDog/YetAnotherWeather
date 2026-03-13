//
//  WeatherNetworkProtocol.swift
//  YetAnotherWeather
//
//  Created by vladukha on 20.02.2026.
//


import Foundation
import CoreLocation

protocol WeatherNetworkProtocol {
    func loadCurrentWeather(
        coordinates: CLLocationCoordinate2D
    ) async throws -> WeatherByLocation
    func loadWeatherForDays(
        coordinates: CLLocationCoordinate2D,
        days: Int
    ) async throws -> WeatherByLocation
}



