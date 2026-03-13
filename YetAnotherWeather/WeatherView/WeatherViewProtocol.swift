//
//  WeatherViewProtocol.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//
import UIKit

protocol WeatherViewProtocol: AnyObject {
    func showLoading()
    func hideLoading()
    func displayWeather(_ weather: WeatherByLocation)
    func displayError(_ message: String)
    func displayRequestLocationButton()
    func hideRequestLocationButton()
    func hideError()
    func displayTryAgainButton()
    func hideTryAgainButton()
}
