//
//  ForecastViewModelTests.swift
//  ForecastDayTests
//
//  Created by Vlady Todorchuk on 26.12.2026.
//

import CoreLocation
import Testing
@testable import WeatherApp

private struct MockNetworkManager: NetworkManager {
    var cityForecastResult: Result<ForecastResponse, Error> = .success(MockData.mockForecastResponse())
    var detailedForecastResult: Result<DetailedForecastResponse, Error> = .success(
        DetailedForecastResponse(
            city: CityInfo(
                id: 1,
                name: "Lviv",
                coord: Coordinate(lon: 24.0311, lat: 49.8429),
                country: "UA",
                population: 720_000,
                timezone: 7200
            ),
            cod: "200",
            message: 0.0,
            cnt: 1,
            list: [MockData.mockForecastDay()]
        )
    )

    func fetchCityForecast(lat: CLLocationDegrees, lon: CLLocationDegrees) async throws -> ForecastResponse {
        try cityForecastResult.get()
    }

    func fetchDetailedForecast(lat: CLLocationDegrees, lon: CLLocationDegrees, cnt: Int) async throws -> DetailedForecastResponse {
        try detailedForecastResult.get()
    }
}

@MainActor
struct ForecastViewModelTests {
    @Test func fetchCityForecastReturnsForecastOnSuccess() async {
        let expected = MockData.mockForecastResponse(name: "Lviv")
        let viewModel = ForecastViewModel(
            networkManager: MockNetworkManager(cityForecastResult: .success(expected))
        )

        let result = await viewModel.fetchCityForecast(lat: 49.8429, lon: 24.0311)

        #expect(result?.name == "Lviv")
        #expect(viewModel.errorMessage == nil)
    }

    @Test func fetchCityForecastSetsErrorMessageOnFailure() async {
        let viewModel = ForecastViewModel(
            networkManager: MockNetworkManager(cityForecastResult: .failure(WeatherNetworkError.httpError(statusCode: 500)))
        )

        let result = await viewModel.fetchCityForecast(lat: 49.8429, lon: 24.0311)

        #expect(result == nil)
        #expect(viewModel.errorMessage == WeatherNetworkError.httpError(statusCode: 500).errorDescription)
    }

    @Test func fetchDetailedForecastReturnsDaysOnSuccess() async {
        let viewModel = ForecastViewModel(networkManager: MockNetworkManager())

        let result = await viewModel.fetchDetailedForecast(lat: 49.8429, lon: 24.0311)

        #expect(result?.list.count == 1)
        #expect(viewModel.errorMessage == nil)
    }
}
