//
//  CitiesView.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import SwiftUI

struct CitiesView: View {
    @Environment(LocationViewModel.self) private var locationViewModel
    @Environment(ForecastViewModel.self) private var forecastViewModel
    @Environment(MainRouter.self) private var mainRouter

    var body: some View {
        VStack {
            header()

            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(locationViewModel.pinnedCities) { city in
                        Button {
                            mainRouter.navigate(to: .forecast(city: city))
                        } label: {
                            cityDetails(city: city)
                        }
                        .buttonStyle(.plain)
                        .task(id: city.id) {
                            await fetchCityForecast(for: city)
                        }
                    }
                }
            }
        }
        .padding()
        .navigationBarBackButtonHidden(true)
        .background(CustomBackground())
    }

    private func fetchCityForecast(for city: City) async {
        guard let forecast = await forecastViewModel.fetchCityForecast(lat: city.lat, lon: city.lon) else {
            return
        }
        if let index = locationViewModel.pinnedCities.firstIndex(where: { $0.id == city.id }) {
            locationViewModel.pinnedCities[index].forecast = forecast
        }
    }

    @ViewBuilder
    private func header() -> some View {
        HStack {
            Button {
                mainRouter.navigate(to: .search)
            } label: {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Search cities")

            Spacer()
            Text("Cities")
                .font(.headline)
                .fontWeight(.semibold)
        }
    }

    @ViewBuilder
    private func cityDetails(city: City) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(.white)
            .frame(height: 100)
            .overlay {
                HStack(alignment: .top) {
                    VStack(alignment: .leading) {
                        Text(city.name).font(.title)
                        Spacer()
                        if locationViewModel.currentCity == city {
                            Text("My Location").font(.footnote)
                        } else {
                            Text(city.forecast?.dateTime() ?? .now, format: .dateTime.hour().minute())
                                .font(.headline)
                        }
                        Text(city.forecast?.weatherDescription ?? "").font(.footnote)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(city.forecast?.currentTemp ?? "--")
                            .font(.title)
                        Spacer()
                        Text("\(city.forecast?.tempMax ?? "H: --")   \(city.forecast?.tempMin ?? "L: --")")
                            .font(.headline)
                    }
                }
                .padding()
            }
    }
}

#Preview {
    CitiesView()
        .environment(LocationViewModel())
        .environment(ForecastViewModel(networkManager: WeatherNetworkManager()))
        .environment(MainRouter())
}
