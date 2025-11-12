import Foundation
import SwiftUI
import Combine

class WeatherViewModel: ObservableObject {
    @Published var currentWeather: CurrentWeatherResponse?
    @Published var forecast: ForecastResponse?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var units: AppUnits
    
    private let weatherService: WeatherServiceProtocol
    let settingsViewModel: SettingsViewModel
    private var cancellables = Set<AnyCancellable>()
    init(weatherService: WeatherServiceProtocol = WeatherService(), 
         settingsViewModel: SettingsViewModel = SettingsViewModel()) {
        self.weatherService = weatherService
        self.settingsViewModel = settingsViewModel
        self.units = settingsViewModel.units
        
        settingsViewModel.$units
            .sink { [weak self] newUnits in
                self?.units = newUnits
            }
            .store(in: &cancellables)
    }
    
    @MainActor
    func fetchWeather(for query: String) async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let currentTask = weatherService.fetchCurrentWeather(query: query)
            async let forecastTask = weatherService.fetchForecast(query: query, days: 3)
            
            let (current, forecast) = try await (currentTask, forecastTask)
            
            self.currentWeather = current
            self.forecast = forecast
            self.isLoading = false
        } catch {
            self.errorMessage = error.localizedDescription
            self.isLoading = false
        }
    }
    
    @MainActor
    func fetchWeatherForLocation(latitude: Double, longitude: Double) async {
        let query = "\(latitude),\(longitude)"
        await fetchWeather(for: query)
    }
    
    func getTemperature(_ tempC: Double, _ tempF: Double) -> Double {
        units.temperatureUnit == .celsius ? tempC : tempF
    }
    
    func getWindSpeed(_ windKph: Double, _ windMph: Double) -> Double {
        units.windUnit == .metric ? windKph : windMph
    }
    
    func getWindUnit() -> String {
        units.windUnit.symbol
    }
}


