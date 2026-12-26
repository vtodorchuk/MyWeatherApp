//
//  SearchCityView.swift
//  WeatherApp
//
//  Created by Vlady Todorchuk on 19.06.2025.
//

import SwiftUI

struct SearchCityView: View {
    @Environment(LocationViewModel.self) private var locationViewModel
    @Environment(ForecastViewModel.self) private var forecastViewModel
    @Environment(MainRouter.self) private var mainRouter

    @State private var searchViewModel = SearchViewModel()
    @State private var searchField = ""

    var body: some View {
        VStack {
            header()
            searchBar()

            ScrollView {
                LazyVStack {
                    if let city = locationViewModel.currentCity {
                        Button {
                            processSearchResult(city: city)
                        } label: {
                            homeSuggestion(city: city).padding()
                        }
                    }

                    ForEach(searchViewModel.searchResults) { city in
                        Button {
                            processSearchResult(city: city)
                        } label: {
                            cityDetails(city: city)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .padding()
        .navigationBarBackButtonHidden(true)
        .background(CustomBackground())
    }

    @ViewBuilder
    private func homeSuggestion(city: City) -> some View {
        HStack {
            VStack(alignment: .leading) {
                HStack {
                    Image(systemName: "house.fill")
                    Text("Home").font(.headline)
                }
                .fontWeight(.semibold)

                HStack {
                    Text("\(city.name.capitalized),")
                    Text(city.state.capitalized)
                }

                Divider()
            }

            Image(systemName: "chevron.right").foregroundStyle(.black)
        }
        .foregroundStyle(.black)
    }

    @ViewBuilder
    private func searchBar() -> some View {
        HStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.white)
                .frame(height: 36)
                .overlay {
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Search City", text: $searchField)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .onChange(of: searchField) { _, newValue in
                                searchViewModel.searchPlaces(newValue)
                            }
                            .foregroundStyle(.black)
                    }
                    .padding(.horizontal)
                }

            if !searchField.isEmpty {
                Button("Cancel") {
                    withAnimation {
                        searchField = ""
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func header() -> some View {
        HStack {
            Button {
                mainRouter.popBack(count: 1)
            } label: {
                Image(systemName: "chevron.backward")
                    .foregroundStyle(.black)
            }
            .accessibilityLabel("Back")
            .opacity(mainRouter.hasPreviousDestination() ? 1 : 0)
            .disabled(!mainRouter.hasPreviousDestination())

            Spacer()
            Text("Search")
                .font(.headline)
                .fontWeight(.semibold)
        }
    }

    @ViewBuilder
    private func cityDetails(city: City) -> some View {
        VStack(alignment: .leading) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(city.name.capitalized),").font(.title)
                Text(city.state.capitalized).font(.callout)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.black)
            }

            Divider()
        }
        .foregroundStyle(.black)
    }

    private func processSearchResult(city: City) {
        mainRouter.navigate(to: .forecast(city: city))
    }
}

#Preview {
    NavigationStack {
        SearchCityView()
            .environment(LocationViewModel())
            .environment(ForecastViewModel(networkManager: WeatherNetworkManager()))
            .environment(MainRouter())
    }
}
