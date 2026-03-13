import Foundation
import CoreLocation
import Combine

enum LocationServiceError: Error {
    case denied
    case restricted
    case unableToFindLocation
    case notDetermined
}



final class LocationService: NSObject, LocationServiceProtocol {
    private let locationManager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocationCoordinate2D, Error>?
    public let authorizationStatus: CurrentValueSubject<CLAuthorizationStatus?, Never> = .init(nil)
    
    override init() {
        super.init()
        locationManager.delegate = self
    }
    
    func requestCurrentLocation() async throws -> CLLocationCoordinate2D {
        let status = CLLocationManager.authorizationStatus()
        switch status {
        case .notDetermined:
            throw LocationServiceError.notDetermined
        case .restricted:
            throw LocationServiceError.restricted
        case .denied:
            throw LocationServiceError.denied
        case .authorizedWhenInUse, .authorizedAlways:
            break // OK
        @unknown default:
            throw LocationServiceError.denied
        }
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            self.locationManager.requestLocation()
        }
    }

    func requestLocationAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }
}

extension LocationService: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        print("got location")
        if let location = locations.first {
            continuation?.resume(returning: location.coordinate)
            continuation = nil
        } else {
            continuation?.resume(throwing: LocationServiceError.unableToFindLocation)
            continuation = nil
        }
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Gor error \(error.localizedDescription)")
        continuation?.resume(throwing: error)
        continuation = nil
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        print("Got status \(status)")
        self.authorizationStatus.send(status)
    }
}
