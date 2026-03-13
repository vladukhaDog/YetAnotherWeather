//
//  LocationServiceProtocol.swift
//  YetAnotherWeather
//
//  Created by vladukha on 13.03.2026.
//
import CoreLocation
import Combine

protocol LocationServiceProtocol: AnyObject {
    func requestCurrentLocation() async throws -> CLLocationCoordinate2D
    func requestLocationAuthorization()
    var authorizationStatus: CurrentValueSubject<CLAuthorizationStatus?, Never> { get }
}
