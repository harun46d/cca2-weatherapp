import SwiftUI

struct WeatherDetailSheet: View {
    let currentWeather: CurrentWeatherResponse
    let forecast: ForecastResponse?
    let viewModel: WeatherViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var favoritesViewModel = FavoritesViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    CurrentWeatherSection(
                        weather: currentWeather,
                        viewModel: viewModel,
                        favoritesViewModel: favoritesViewModel
                    )
                    
                    if let forecast = forecast {
                        ForecastSection(
                            forecast: forecast,
                            viewModel: viewModel
                        )
                    }
                }
                .padding()
            }
            .navigationTitle(currentWeather.location.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    WeatherDetailSheet(
        currentWeather: CurrentWeatherResponse(
            location: Location(name: "Berlin", country: "Germany", lat: 52.52, lon: 13.405),
            current: CurrentWeather(
                tempC: 20.0,
                tempF: 68.0,
                condition: WeatherCondition(text: "Sunny", icon: "//cdn.weatherapi.com/weather/64x64/day/113.png"),
                windMph: 10.0,
                windKph: 16.0,
                humidity: 65
            )
        ),
        forecast: nil,
        viewModel: WeatherViewModel()
    )
}

