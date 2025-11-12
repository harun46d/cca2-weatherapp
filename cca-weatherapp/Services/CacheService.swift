import Foundation

protocol CacheServiceProtocol {
    func save<T: Codable>(_ object: T, forKey key: String)
    func load<T: Codable>(_ type: T.Type, forKey key: String) -> T?
    func remove(forKey key: String)
    func clear()
}

class CacheService: CacheServiceProtocol {
    private let cacheDirectory: URL
    
    init() {
        let cacheDir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.cacheDirectory = cacheDir.appendingPathComponent("WeatherCache")
        
        if !FileManager.default.fileExists(atPath: cacheDirectory.path) {
            try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        }
    }
    
    func save<T: Codable>(_ object: T, forKey key: String) {
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(object)
            try data.write(to: fileURL)
        } catch {
            print("Failed to cache \(key): \(error)")
        }
    }
    
    func load<T: Codable>(_ type: T.Type, forKey key: String) -> T? {
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            return try decoder.decode(type, from: data)
        } catch {
            print("Failed to load cache \(key): \(error)")
            return nil
        }
    }
    
    func remove(forKey key: String) {
        let fileURL = cacheDirectory.appendingPathComponent("\(key).json")
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    func clear() {
        try? FileManager.default.removeItem(at: cacheDirectory)
        try? FileManager.default.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
    }
}

struct CachedWeatherData: Codable {
    let currentWeather: CurrentWeatherResponse
    let forecast: ForecastResponse?
    let timestamp: Date
    let query: String
    
    var isExpired: Bool {
        let cacheDuration: TimeInterval = 10 * 60
        return Date().timeIntervalSince(timestamp) > cacheDuration
    }
}

