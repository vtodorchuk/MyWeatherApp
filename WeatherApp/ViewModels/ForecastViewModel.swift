//
//  ForecastViewModel.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import CoreLocation
import Foundation
import Observation

@MainActor
@Observable
final class ForecastViewModel {
    private let networkManager: NetworkManager

    var errorMessage: String?

    init(networkManager: NetworkManager) {
        self.networkManager = networkManager
    }

    func fetchCityForecast(lat: CLLocationDegrees, lon: CLLocationDegrees) async -> ForecastResponse? {
        do {
            errorMessage = nil
            return try await networkManager.fetchCityForecast(lat: lat, lon: lon)
        } catch is CancellationError {
            return nil
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func fetchDetailedForecast(lat: CLLocationDegrees, lon: CLLocationDegrees, days: Int = 16) async -> DetailedForecastResponse? {
        do {
            errorMessage = nil
            return try await networkManager.fetchDetailedForecast(lat: lat, lon: lon, cnt: days)
        } catch is CancellationError {
            return nil
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }
}
