//
//  LocationViewModel.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import CoreLocation
import Foundation
import Observation

@MainActor
@Observable
final class LocationViewModel: NSObject, CLLocationManagerDelegate {
    var pinnedCities: [City] = []
    var currentUserLocation: CLLocationCoordinate2D?
    var currentCity: City?

    var isAlertShown = false
    var locationAuthorizationStatus: LocationAuthorizationStatus?

    private var locationManager: CLLocationManager?
    private let geocoder = CLGeocoder()
    private var geocodeTask: Task<Void, Never>?

    func checkIfLocationServicesIsEnabled() {
        let manager = CLLocationManager()
        manager.delegate = self
        locationManager = manager
        checkLocationAuthorizationStatus()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor [weak self] in
            self?.checkLocationAuthorizationStatus()
        }
    }

    func togglePinnedCity(_ city: City) {
        if let index = pinnedCities.firstIndex(where: { $0.id == city.id }) {
            pinnedCities.remove(at: index)
        } else {
            pinnedCities.append(city)
        }
    }

    private func checkLocationAuthorizationStatus() {
        guard let locationManager else { return }

        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted:
            locationAuthorizationStatus = .restricted
            isAlertShown = true
        case .denied:
            locationAuthorizationStatus = .denied
            isAlertShown = true
        case .authorizedAlways, .authorizedWhenInUse:
            if let location = locationManager.location {
                currentUserLocation = location.coordinate
                fetchCity(from: location)
            }
        @unknown default:
            break
        }
    }

    private func fetchCity(from location: CLLocation) {
        geocodeTask?.cancel()
        geocodeTask = Task { [weak self] in
            guard let self else { return }
            do {
                let placemarks = try await geocoder.reverseGeocodeLocation(location)
                guard !Task.isCancelled, let placemark = placemarks.first else { return }

                if let locality = placemark.locality, let country = placemark.country {
                    currentCity = City(
                        name: locality,
                        state: country,
                        lon: location.coordinate.longitude,
                        lat: location.coordinate.latitude
                    )
                }
            } catch {
                // Reverse geocoding can fail offline or when cancelled; keep currentCity unchanged.
            }
        }
    }
}

enum LocationAuthorizationStatus {
    case restricted
    case denied

    var title: String {
        switch self {
        case .restricted:
            "Location Services are restricted"
        case .denied:
            "Location Services are denied"
        }
    }

    var message: String {
        "You can enable Location Services in Settings."
    }
}
