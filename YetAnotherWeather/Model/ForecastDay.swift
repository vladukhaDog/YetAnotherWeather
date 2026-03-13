//
//  ForecastDay.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//


struct ForecastDay: Codable {
    let date: String
    let date_epoch: Int
    let day: DayForecast
    let astro: Astro
    let hour: [HourForecast]
}