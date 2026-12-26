//
//  SearchViewModel.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import Foundation
import MapKit
import Observation

@MainActor
@Observable
final class SearchViewModel: NSObject, MKLocalSearchCompleterDelegate {
    var searchResults: [City] = []

    private let searchCompleter = MKLocalSearchCompleter()
    private var searchTask: Task<Void, Never>?

    override init() {
        super.init()
        searchCompleter.delegate = self
        searchCompleter.resultTypes = .address
    }

    func searchPlaces(_ searchText: String) {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            searchTask?.cancel()
            searchResults = []
            return
        }

        searchCompleter.queryFragment = trimmed
    }

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let completions = Array(completer.results.prefix(5))

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.searchTask?.cancel()
            self.searchTask = Task {
                var cities: [City] = []

                for completion in completions {
                    if Task.isCancelled { return }

                    let searchRequest = MKLocalSearch.Request(completion: completion)
                    let search = MKLocalSearch(request: searchRequest)

                    do {
                        let response = try await search.start()
                        if let item = response.mapItems.first {
                            let coordinate = item.placemark.coordinate
                            let cityName = item.placemark.locality ?? completion.title
                            let country = item.placemark.country ?? ""

                            cities.append(
                                City(
                                    name: cityName,
                                    state: country,
                                    lon: coordinate.longitude,
                                    lat: coordinate.latitude
                                )
                            )
                        }
                    } catch {
                        continue
                    }
                }

                if !Task.isCancelled {
                    self.searchResults = cities
                }
            }
        }
    }
}
