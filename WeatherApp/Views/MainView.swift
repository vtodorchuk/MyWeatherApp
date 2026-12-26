//
//  MainView.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import SwiftUI

struct MainView: View {
    @Environment(MainRouter.self) private var mainRouter

    var body: some View {
        @Bindable var router = mainRouter

        NavigationStack(path: $router.path) {
            CitiesView()
                .navigationDestination(for: MainDestination.self) { destination in
                    switch destination {
                    case .cities:
                        CitiesView()
                    case .forecast(let city):
                        ForecastView(city: city)
                    case .search:
                        SearchCityView()
                    }
                }
        }
    }
}

#Preview {
    MainView()
        .environment(LocationViewModel())
        .environment(ForecastViewModel(networkManager: WeatherNetworkManager()))
        .environment(MainRouter())
}
