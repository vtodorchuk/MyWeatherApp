//
//  WeatherNetworkManager.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import CoreLocation
import Foundation

enum WeatherNetworkError: LocalizedError, Equatable {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Missing OpenWeatherMap API key. Add WEATHER_API_KEY to Config.xcconfig."
        case .invalidURL:
            return "Failed to construct a valid request URL."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let statusCode):
            return "Weather API returned HTTP status code \(statusCode)."
        }
    }
}

protocol NetworkManager: Sendable {
    func fetchCityForecast(lat: CLLocationDegrees, lon: CLLocationDegrees) async throws -> ForecastResponse
    func fetchDetailedForecast(lat: CLLocationDegrees, lon: CLLocationDegrees, cnt: Int) async throws -> DetailedForecastResponse
}

final class WeatherNetworkManager: NetworkManager {
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    private let session: URLSession
    private let apiKeyProvider: @Sendable () -> String?

    init(
        session: URLSession = .shared,
        apiKeyProvider: @escaping @Sendable () -> String? = {
            Bundle.main.object(forInfoDictionaryKey: "WEATHER_API_KEY") as? String
        }
    ) {
        self.session = session
        self.apiKeyProvider = apiKeyProvider
    }

    func fetchCityForecast(lat: CLLocationDegrees, lon: CLLocationDegrees) async throws -> ForecastResponse {
        let url = try makeURL(
            endpoint: "/weather",
            queryItems: [
                URLQueryItem(name: "lat", value: String(lat)),
                URLQueryItem(name: "lon", value: String(lon))
            ]
        )
        return try await performRequest(url: url)
    }

    func fetchDetailedForecast(lat: CLLocationDegrees, lon: CLLocationDegrees, cnt: Int) async throws -> DetailedForecastResponse {
        let url = try makeURL(
            endpoint: "/forecast/daily",
            queryItems: [
                URLQueryItem(name: "lat", value: String(lat)),
                URLQueryItem(name: "lon", value: String(lon)),
                URLQueryItem(name: "cnt", value: String(cnt))
            ]
        )
        return try await performRequest(url: url)
    }

    private func makeURL(endpoint: String, queryItems: [URLQueryItem]) throws -> URL {
        let apiKey = try resolvedAPIKey()
        guard var components = URLComponents(string: baseURL + endpoint) else {
            throw WeatherNetworkError.invalidURL
        }

        components.queryItems = queryItems + [URLQueryItem(name: "appid", value: apiKey)]

        guard let url = components.url else {
            throw WeatherNetworkError.invalidURL
        }
        return url
    }

    private func resolvedAPIKey() throws -> String {
        guard
            let apiKey = apiKeyProvider()?.trimmingCharacters(in: .whitespacesAndNewlines),
            !apiKey.isEmpty,
            apiKey != "$(WEATHER_API_KEY)",
            apiKey != "YOUR_OPENWEATHERMAP_API_KEY"
        else {
            throw WeatherNetworkError.missingAPIKey
        }
        return apiKey
    }

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherNetworkError.invalidResponse
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw WeatherNetworkError.httpError(statusCode: httpResponse.statusCode)
        }

        return try JSONDecoder().decode(T.self, from: data)
    }
}
