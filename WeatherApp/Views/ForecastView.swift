//
//  ForecastView.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import SwiftUI

struct ForecastView: View {
    @Environment(LocationViewModel.self) private var locationViewModel
    @Environment(ForecastViewModel.self) private var forecastViewModel
    @Environment(MainRouter.self) private var mainRouter

    @State private var city: City

    init(city: City) {
        _city = State(initialValue: city)
    }

    var body: some View {
        ZStack {
            CustomBackground()

            VStack {
                header()

                VStack(alignment: .center, spacing: 15) {
                    HStack {
                        Image(systemName: "location")
                        Text(locationViewModel.currentCity?.id == city.id ? "Current Location" : "City")
                            .foregroundStyle(.black)
                            .font(.caption)
                    }

                    Group {
                        Text(city.name.capitalized)
                            .font(.headline)
                        Text(city.forecast?.currentTemp ?? "--")
                            .font(.largeTitle)
                    }
                    .fontDesign(.rounded)

                    Text(city.forecast?.weatherDescription ?? "--")

                    HStack(alignment: .bottom, spacing: 20) {
                        Text(city.forecast?.tempMax ?? "--")
                        Text(city.forecast?.tempMin ?? "--")
                    }
                }
                .padding(.vertical, 25)

                ScrollView {
                    VStack(alignment: .center, spacing: 30) {
                        VStack {
                            HStack {
                                Label("General", systemImage: "list.bullet.clipboard")
                                    .font(.footnote)
                                Spacer()
                            }

                            Divider()

                            ScrollView(.horizontal) {
                                HStack {
                                    MainForecastView(city: city)
                                        .frame(width: 200, height: 120)

                                    if let rain = city.forecast?.rain {
                                        RainView(rain: rain)
                                            .frame(width: 200, height: 120)
                                    }

                                    if let clouds = city.forecast?.clouds {
                                        CloudsView(clouds: clouds)
                                            .frame(width: 200, height: 120)
                                    }

                                    if let wind = city.forecast?.wind {
                                        WindView(wind: wind)
                                            .frame(width: 200, height: 120)
                                    }
                                }
                            }
                            .scrollIndicators(.hidden)
                        }

                        if let detailedForecast = city.detailedForecast {
                            DetailedForecastView(detailedForecast: detailedForecast)
                                .padding(.vertical)
                        }
                    }
                }
                .scrollIndicators(.never)
            }
            .padding()
            .navigationBarBackButtonHidden(true)
            .task(id: city.id) {
                async let currentForecast = forecastViewModel.fetchCityForecast(lat: city.lat, lon: city.lon)
                async let detailedForecast = forecastViewModel.fetchDetailedForecast(lat: city.lat, lon: city.lon)

                if let forecast = await currentForecast {
                    city.forecast = forecast
                }
                if let detailed = await detailedForecast {
                    city.detailedForecast = detailed
                }
            }
        }
    }

    @ViewBuilder
    private func header() -> some View {
        HStack {
            Button {
                mainRouter.navigateToRoot()
            } label: {
                Image(systemName: "chevron.backward")
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Back to Cities")
            .opacity(mainRouter.hasPreviousDestination() ? 1 : 0)
            .disabled(!mainRouter.hasPreviousDestination())

            Spacer()
            Text(city.forecast?.dateTime() ?? .now, format: .dateTime.hour().minute())
            Spacer()

            Button {
                city.pinned.toggle()
                locationViewModel.togglePinnedCity(city)
            } label: {
                Image(systemName: city.pinned ? "pin.slash" : "pin")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.black)
            }
            .accessibilityLabel(city.pinned ? "Unpin city" : "Pin city")
        }
    }
}

#Preview {
    ForecastView(city: .init(name: "Lviv", lon: 24.0311, lat: 49.8429))
        .environment(LocationViewModel())
        .environment(ForecastViewModel(networkManager: WeatherNetworkManager()))
        .environment(MainRouter())
}
