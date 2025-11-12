import SwiftUI
import CoreLocation

struct ContentView: View {
    @StateObject private var settingsViewModel = SettingsViewModel()
    
    init() {
        let settingsVM = SettingsViewModel()
        _settingsViewModel = StateObject(wrappedValue: settingsVM)
    }
    
    var body: some View {
        TabView {
            LocationView(weatherViewModel: WeatherViewModel(settingsViewModel: settingsViewModel))
                .tabItem {
                    Label("Location", systemImage: "location.fill")
                }
            
            FavoritesView(settingsViewModel: settingsViewModel)
                .tabItem {
                    Label("Favorites", systemImage: "star.fill")
                }
        }
    }
}

#Preview {
    ContentView()
}
