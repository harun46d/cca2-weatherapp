import Foundation

enum TemperatureUnit: String, CaseIterable, Codable {
    case celsius = "celsius"
    case fahrenheit = "fahrenheit"
    
    var displayName: String {
        switch self {
        case .celsius:
            return "Celsius (°C)"
        case .fahrenheit:
            return "Fahrenheit (°F)"
        }
    }
    
    var symbol: String {
        switch self {
        case .celsius:
            return "°C"
        case .fahrenheit:
            return "°F"
        }
    }
}

enum WindUnit: String, CaseIterable, Codable {
    case metric = "metric"
    case imperial = "imperial"
    
    var displayName: String {
        switch self {
        case .metric:
            return "Metric (km/h)"
        case .imperial:
            return "Imperial (mph)"
        }
    }
    
    var symbol: String {
        switch self {
        case .metric:
            return "km/h"
        case .imperial:
            return "mph"
        }
    }
}

struct AppUnits: Codable {
    var temperatureUnit: TemperatureUnit
    var windUnit: WindUnit
    
    init(temperatureUnit: TemperatureUnit = .celsius, windUnit: WindUnit = .metric) {
        self.temperatureUnit = temperatureUnit
        self.windUnit = windUnit
    }
}
