import Foundation
import CoreLocation
import SwiftUI
import Combine

class LocationViewModel: ObservableObject {
    @Published var currentLocation: CLLocation?
    @Published var permissionStatus: LocationPermissionStatus = .notDetermined
    @Published var errorMessage: String?
    
    private let locationService: LocationServiceProtocol
    
    init(locationService: LocationServiceProtocol = LocationService()) {
        self.locationService = locationService
        self.permissionStatus = locationService.permissionStatus
        
        if let service = locationService as? LocationService {
            service.onPermissionChanged = { [weak self] newStatus in
                Task { @MainActor in
                    self?.permissionStatus = newStatus
                }
            }
        }
    }
    @MainActor
    func requestPermission() {
        locationService.requestPermission()
        permissionStatus = locationService.permissionStatus
    }
    
    @MainActor
    func fetchCurrentLocation() async {
        do {
            let location = try await locationService.requestLocation()
            self.currentLocation = location
            self.errorMessage = nil
            self.permissionStatus = locationService.permissionStatus
        } catch {
            self.errorMessage = error.localizedDescription
            self.permissionStatus = locationService.permissionStatus
        }
    }
    
    @MainActor
    func updatePermissionStatus() {
        permissionStatus = locationService.permissionStatus
    }
}


