//
//  WeatherAppApp.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import SwiftUI

@main
struct WeatherAppApp: App {
    @State private var locationViewModel = LocationViewModel()
    @State private var forecastViewModel = ForecastViewModel(networkManager: WeatherNetworkManager())
    @State private var router = MainRouter()

    var body: some Scene {
        WindowGroup {
            MainView()
                .task {
                    locationViewModel.checkIfLocationServicesIsEnabled()
                }
                .alert(
                    locationViewModel.locationAuthorizationStatus?.title ?? "",
                    isPresented: $locationViewModel.isAlertShown
                ) {
                    Button("OK", role: .cancel) {}
                    Button("Open Settings") {
                        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(settingsURL)
                        }
                        locationViewModel.locationAuthorizationStatus = nil
                        locationViewModel.isAlertShown = false
                    }
                } message: {
                    Text(locationViewModel.locationAuthorizationStatus?.message ?? "")
                }
        }
        .environment(locationViewModel)
        .environment(forecastViewModel)
        .environment(router)
    }
}
