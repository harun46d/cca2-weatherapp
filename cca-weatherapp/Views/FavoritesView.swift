import SwiftUI

struct FavoritesView: View {
    @StateObject private var favoritesViewModel = FavoritesViewModel()
    @StateObject private var weatherViewModel: WeatherViewModel
    @State private var showWeatherDetail = false
    @State private var showSettings = false
    
    init(settingsViewModel: SettingsViewModel? = nil) {
        if let settingsVM = settingsViewModel {
            _weatherViewModel = StateObject(wrappedValue: WeatherViewModel(settingsViewModel: settingsVM))
        } else {
            _weatherViewModel = StateObject(wrappedValue: WeatherViewModel())
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchView(settingsViewModel: weatherViewModel.settingsViewModel)
                    .padding(.bottom)
                
                List {
                if favoritesViewModel.favorites.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "star")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                        Text("No favorites yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Add locations to favorites from weather details")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                } else {
                    ForEach(favoritesViewModel.favorites) { favorite in
                        FavoriteRow(
                            favorite: favorite,
                            favoritesViewModel: favoritesViewModel,
                            weatherViewModel: weatherViewModel,
                            showWeatherDetail: $showWeatherDetail
                        )
                    }
                    .onDelete(perform: deleteFavorite)
                }
                }
            }
            .navigationTitle("Favorites")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showWeatherDetail) {
                if let currentWeather = weatherViewModel.currentWeather {
                    WeatherDetailSheet(
                        currentWeather: currentWeather,
                        forecast: weatherViewModel.forecast,
                        viewModel: weatherViewModel
                    )
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(settingsViewModel: weatherViewModel.settingsViewModel)
            }
        }
    }
    
    private func deleteFavorite(at offsets: IndexSet) {
        for index in offsets {
            favoritesViewModel.removeFavorite(at: index)
        }
    }
}

struct FavoriteRow: View {
    let favorite: FavoriteLocation
    let favoritesViewModel: FavoritesViewModel
    let weatherViewModel: WeatherViewModel
    @Binding var showWeatherDetail: Bool
    @State private var isLoading = false
    
    var body: some View {
        Button(action: loadWeather) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(favorite.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    if let country = favorite.country {
                        Text(country)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                if isLoading {
                    ProgressView()
                } else {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    private func loadWeather() {
        guard !isLoading else { return }
        guard favorite.latitude != 0 && favorite.longitude != 0 else {
            favoritesViewModel.removeFavorite(favorite)
            return
        }
        isLoading = true
        Task {
            await weatherViewModel.fetchWeatherForLocation(
                latitude: favorite.latitude,
                longitude: favorite.longitude
            )
            await MainActor.run {
                isLoading = false
                if weatherViewModel.currentWeather != nil {
                    showWeatherDetail = true
                }
            }
        }
    }
}

#Preview {
    FavoritesView()
}
