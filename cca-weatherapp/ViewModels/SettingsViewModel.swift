import Foundation
import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @Published var units: AppUnits
    
    private let userDefaults = UserDefaults.standard
    
    init() {
        if let data = userDefaults.data(forKey: Constants.userSettingsKey),
           let decoded = try? JSONDecoder().decode(AppUnits.self, from: data) {
            self.units = decoded
        } else {
            self.units = AppUnits()
        }
    }
    
    func setTemperatureUnit(_ unit: TemperatureUnit) {
        units.temperatureUnit = unit
        saveSettings()
    }
    
    func setWindUnit(_ unit: WindUnit) {
        units.windUnit = unit
        saveSettings()
    }
    
    private func saveSettings() {
        if let encoded = try? JSONEncoder().encode(units) {
            userDefaults.set(encoded, forKey: Constants.userSettingsKey)
        }
    }
}

