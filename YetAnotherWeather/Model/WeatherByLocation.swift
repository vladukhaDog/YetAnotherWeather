//
//  WeatherByLocation.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//


struct WeatherByLocation: Codable {
    let location: WeatherLocation
    let current: Weather
    let forecast: Forecast?
}