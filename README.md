# MyWeatherApp

A native iOS weather application built with **SwiftUI**, **Swift Concurrency**, and **Observation (`@Observable`)**, displaying current conditions and 16-day forecasts powered by the OpenWeatherMap API.

## Screenshots

<table>
  <tr>
    <td><img src="https://github.com/user-attachments/assets/bda1470f-6c50-41d5-a2f3-b5200c33d355"/></td>
    <td><img src="https://github.com/user-attachments/assets/7ed7d57f-2734-49c4-b83c-da72bf08ed8d"/></td>
    <td><img src="https://github.com/user-attachments/assets/9c69521e-a340-411c-a06f-462e43261e43"/></td>
    <td><img src="https://github.com/user-attachments/assets/7483f62f-fea4-417a-b917-365925c4b04d"/></td>
  </tr>
</table>

## Features

- **Current Location Detection:** Uses `CoreLocation` and reverse geocoding to detect the user's current city with permission handling.
- **City Search:** Real-time city autocomplete powered by `MapKit` (`MKLocalSearchCompleter` & `MKLocalSearch`) with automatic task cancellation on new input.
- **Pinned Cities:** Pin and manage favorite cities with live weather summaries.
- **Detailed Weather & 16-Day Forecast:** Concurrent fetching (`async let`) of current conditions (temperature, feels like, pressure, sea level, wind, clouds, rain) and a 16-day forecast.

## Tech Stack & Architecture

- **UI:** SwiftUI (iOS 18.5+)
- **Architecture:** MVVM with centralized `NavigationPath` routing (`MainRouter`)
- **State Management:** Observation framework (`@Observable`, `@MainActor`, `@Environment`)
- **Concurrency:** Swift Concurrency (`async/await`, `async let`, structured task cancellation)
- **Networking:** `URLSession` + `URLComponents` behind a `Sendable` `NetworkManager` protocol with HTTP status validation and typed errors (`WeatherNetworkError`)
- **Location & Search:** `CoreLocation`, `MapKit`
- **Testing:** Swift Testing (`import Testing`, `@Test`, `#expect`) covering response formatting, date/temperature conversions, and `ForecastViewModel` via protocol-based dependency injection

## Setup

1. Clone the repository and open `WeatherApp.xcodeproj` in Xcode.
2. Get a free API key from [OpenWeatherMap](https://openweathermap.org/api).
3. Open `WeatherApp/Resources/Config.xcconfig` and replace the placeholder with your key:
   ```text
   WEATHER_API_KEY = your_api_key_here
   ```
4. Build and run on an iOS 18.5+ simulator or device (`⌘R`), or run the unit tests (`⌘U`).
