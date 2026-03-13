//
//  WeatherPresenterProtocol.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//
import Foundation

protocol WeatherPresenterProtocol: AnyObject {
    func viewDidLoad()
    func requestLocationAgainTapped()
    func tryAgainTapped()
}
