//
//  WeatherLocation.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//


struct WeatherLocation: Codable {
    let name: String
    let region: String
    let country: String
    let lat: Double
    let lon: Double
    let tz_id: String
    let localtime_epoch: Int
    let localtime: String
}