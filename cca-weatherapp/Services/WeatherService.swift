import Foundation

protocol WeatherServiceProtocol {
    func fetchCurrentWeather(query: String) async throws -> CurrentWeatherResponse
    func fetchForecast(query: String, days: Int) async throws -> ForecastResponse
}

class WeatherService: WeatherServiceProtocol {
    private let networkService: NetworkServiceProtocol
    private let cacheService: CacheServiceProtocol
    private let apiKey: String
    
    init(networkService: NetworkServiceProtocol = NetworkService(), 
         cacheService: CacheServiceProtocol = CacheService(),
         apiKey: String = Constants.weatherAPIKey) {
        self.networkService = networkService
        self.cacheService = cacheService
        self.apiKey = apiKey
        
        if apiKey == "YOUR_API_KEY_HERE" {
            print("⚠️ WARNING: API Key not set! Please replace 'YOUR_API_KEY_HERE' in Constants.swift with your WeatherAPI.com API key.")
        }
    }
    
    func fetchCurrentWeather(query: String) async throws -> CurrentWeatherResponse {
        let cacheKey = "current_\(query)"
        
        if let cached = cacheService.load(CachedWeatherData.self, forKey: cacheKey),
           !cached.isExpired,
           cached.query == query {
            return cached.currentWeather
        }
        
        guard let url = buildURL(endpoint: Constants.currentWeatherEndpoint, query: query) else {
            throw NetworkError.invalidURL
        }
        
        let weather = try await networkService.fetch(url: url) as CurrentWeatherResponse
        
        let cachedData = CachedWeatherData(
            currentWeather: weather,
            forecast: nil,
            timestamp: Date(),
            query: query
        )
        cacheService.save(cachedData, forKey: cacheKey)
        
        return weather
    }
    
    func fetchForecast(query: String, days: Int = 3) async throws -> ForecastResponse {
        let cacheKey = "forecast_\(query)_\(days)"
        
        if let cached = cacheService.load(CachedWeatherData.self, forKey: cacheKey),
           !cached.isExpired,
           cached.query == query,
           let forecast = cached.forecast {
            return forecast
        }
        
        guard let url = buildURL(endpoint: Constants.forecastEndpoint, query: query, days: days) else {
            throw NetworkError.invalidURL
        }
        
        let forecast = try await networkService.fetch(url: url) as ForecastResponse
        
        let currentWeatherResponse = CurrentWeatherResponse(
            location: forecast.location,
            current: forecast.current
        )
        
        let cachedData = CachedWeatherData(
            currentWeather: currentWeatherResponse,
            forecast: forecast,
            timestamp: Date(),
            query: query
        )
        cacheService.save(cachedData, forKey: cacheKey)
        
        return forecast
    }
    
    private func buildURL(endpoint: String, query: String, days: Int? = nil) -> URL? {
        var components = URLComponents(string: Constants.weatherAPIBaseURL + endpoint)
        var queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: query)
        ]
        
        if let days = days {
            queryItems.append(URLQueryItem(name: "days", value: "\(days)"))
        }
        
        components?.queryItems = queryItems
        return components?.url
    }
}


