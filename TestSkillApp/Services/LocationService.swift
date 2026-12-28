import CoreLocation

@MainActor
final class LocationService: NSObject, @MainActor CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private let updates = AsyncThrowingStream<CLLocationCoordinate2D, Error>.makeStream()

    func location() async throws -> CLLocationCoordinate2D {
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        manager.delegate = self
        defer {
            manager.stopUpdatingLocation()
            manager.delegate = nil
            updates.continuation.finish()
        }

        for try await coordinate in updates.stream {
            return coordinate
        }
        throw CancellationError()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        default:
            updates.continuation.finish(throwing: CLError(.denied))
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let fix = locations.last, fix.horizontalAccuracy >= 0 else {
            updates.continuation.finish(throwing: CLError(.locationUnknown))
            return
        }
        updates.continuation.yield(fix.coordinate)
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        updates.continuation.finish(throwing: error)
    }
}
