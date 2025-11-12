import SwiftUI

struct SearchView: View {
    @StateObject private var searchWeatherViewModel: WeatherViewModel
    @State private var searchText = ""
    @State private var showWeatherDetail = false
    @FocusState private var isSearchFocused: Bool
    
    init(settingsViewModel: SettingsViewModel? = nil) {
        if let settingsVM = settingsViewModel {
            _searchWeatherViewModel = StateObject(wrappedValue: WeatherViewModel(settingsViewModel: settingsVM))
        } else {
            _searchWeatherViewModel = StateObject(wrappedValue: WeatherViewModel())
        }
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                TextField("Enter city name", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .focused($isSearchFocused)
                    .onSubmit {
                        searchWeather()
                    }
                
                Button(action: searchWeather) {
                    Image(systemName: "magnifyingglass")
                        .font(.title2)
                }
                .disabled(searchText.isEmpty || searchWeatherViewModel.isLoading)
            }
            .padding()
        }
        .padding()
        .sheet(isPresented: $showWeatherDetail) {
            if let currentWeather = searchWeatherViewModel.currentWeather {
                WeatherDetailSheet(
                    currentWeather: currentWeather,
                    forecast: searchWeatherViewModel.forecast,
                    viewModel: searchWeatherViewModel
                )
            }
        }
    }
    
    private func searchWeather() {
        guard !searchText.isEmpty else { return }
        isSearchFocused = false
        Task {
            await searchWeatherViewModel.fetchWeather(for: searchText)
            await MainActor.run {
                if searchWeatherViewModel.currentWeather != nil {
                    showWeatherDetail = true
                }
            }
        }
    }
}

#Preview {
    SearchView()
}
