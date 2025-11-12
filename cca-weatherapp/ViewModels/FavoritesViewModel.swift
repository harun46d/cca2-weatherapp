import Foundation
import SwiftUI
import Combine

class FavoritesViewModel: ObservableObject {
    @Published var favorites: [FavoriteLocation] = []
    
    private let userDefaults = UserDefaults.standard
    
    init() {
        loadFavorites()
    }
    
    func addFavorite(_ location: FavoriteLocation) {
        guard !favorites.contains(where: { $0.id == location.id }) else { return }
        favorites.append(location)
        saveFavorites()
    }
    
    func removeFavorite(_ location: FavoriteLocation) {
        favorites.removeAll { $0.id == location.id }
        saveFavorites()
    }
    
    func removeFavorite(at index: Int) {
        guard index < favorites.count else { return }
        favorites.remove(at: index)
        saveFavorites()
    }
    
    func isFavorite(_ location: FavoriteLocation) -> Bool {
        favorites.contains { $0.id == location.id }
    }
    
    func isFavorite(name: String, latitude: Double, longitude: Double) -> Bool {
        favorites.contains { favorite in
            favorite.name == name &&
            abs(favorite.latitude - latitude) < 0.001 &&
            abs(favorite.longitude - longitude) < 0.001
        }
    }
    
    private func saveFavorites() {
        if let encoded = try? JSONEncoder().encode(favorites) {
            userDefaults.set(encoded, forKey: Constants.favoriteLocationsKey)
        }
    }
    
    private func loadFavorites() {
        if let data = userDefaults.data(forKey: Constants.favoriteLocationsKey),
           let decoded = try? JSONDecoder().decode([FavoriteLocation].self, from: data) {
            favorites = decoded.filter { $0.latitude != 0 && $0.longitude != 0 }
            if favorites.count != decoded.count {
                saveFavorites()
            }
        }
    }
}

