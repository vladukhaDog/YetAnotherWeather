//
//  Astro.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//


struct Astro: Codable {
    let sunrise: String
    let sunset: String
    let moonrise: String
    let moonset: String
    let moon_phase: String
    let moon_illumination: Int
    let is_moon_up: Int
    let is_sun_up: Int
}