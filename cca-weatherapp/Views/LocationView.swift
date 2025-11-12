import SwiftUI
import CoreLocation

struct LocationView: View {
    @StateObject private var weatherViewModel: WeatherViewModel
    @StateObject private var locationViewModel = LocationViewModel()
    @State private var showSettings = false
    
    init(weatherViewModel: WeatherViewModel? = nil) {
        if let viewModel = weatherViewModel {
            _weatherViewModel = StateObject(wrappedValue: viewModel)
        } else {
            _weatherViewModel = StateObject(wrappedValue: WeatherViewModel())
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                SearchView(settingsViewModel: weatherViewModel.settingsViewModel)
                    .padding(.bottom)
                
                if weatherViewModel.isLoading {
                    LoadingView(message: "Loading weather data...")
                } else if let errorMessage = weatherViewModel.errorMessage {
                    ErrorView(message: errorMessage) {
                        requestLocationAndFetch()
                    }
                } else if let currentWeather = weatherViewModel.currentWeather {
                    ScrollView {
                        VStack(spacing: 0) {
                            LocationWeatherSection(
                                weather: currentWeather,
                                viewModel: weatherViewModel
                            )
                            
                            if let forecast = weatherViewModel.forecast {
                                ForecastSection(
                                    forecast: forecast,
                                    viewModel: weatherViewModel
                                )
                                .padding()
                            }
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.blue)
                        
                        Text("Current Location")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Tap the button below to get weather for your current location")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: requestLocationAndFetch) {
                            HStack {
                                Image(systemName: "location.fill")
                                Text("Get My Location Weather")
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .disabled(locationViewModel.permissionStatus == .denied)
                        
                        if locationViewModel.permissionStatus == .denied {
                            Text("Location permission denied. Please enable it in Settings.")
                                .font(.caption)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("Location")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape")
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: requestLocationAndFetch) {
                        Image(systemName: "arrow.clockwise")
                    }
                    .disabled(locationViewModel.permissionStatus == .denied || weatherViewModel.isLoading)
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(settingsViewModel: weatherViewModel.settingsViewModel)
            }
            .onAppear {
                checkLocationPermission()
            }
            .onChange(of: locationViewModel.permissionStatus) { newStatus in
                if newStatus.isAuthorized {
                    requestLocationAndFetch()
                }
            }
        }
    }
    
    private func checkLocationPermission() {
        locationViewModel.updatePermissionStatus()
        
        if locationViewModel.permissionStatus == .notDetermined {
            locationViewModel.requestPermission()
        } else if locationViewModel.permissionStatus.isAuthorized {
            requestLocationAndFetch()
        }
    }
    
    private func requestLocationAndFetch() {
        if locationViewModel.permissionStatus == .notDetermined {
            locationViewModel.requestPermission()
        } else if locationViewModel.permissionStatus.isAuthorized {
            Task {
                await locationViewModel.fetchCurrentLocation()
                if let location = locationViewModel.currentLocation {
                    await weatherViewModel.fetchWeatherForLocation(
                        latitude: location.coordinate.latitude,
                        longitude: location.coordinate.longitude
                    )
                }
            }
        }
    }
}

struct LocationWeatherSection: View {
    let weather: CurrentWeatherResponse
    let viewModel: WeatherViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text(weather.location.name)
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text(weather.location.country)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            AsyncImage(url: URL(string: "https:\(weather.current.condition.icon)")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                ProgressView()
            }
            .frame(width: 100, height: 100)
            
            Text("\(Int(viewModel.getTemperature(weather.current.tempC, weather.current.tempF)))°")
                .font(.system(size: 64, weight: .light))
            
            Text(weather.current.condition.text)
                .font(.title2)
                .foregroundColor(.secondary)
            
            HStack(spacing: 30) {
                WeatherDetailItem(
                    icon: "humidity",
                    label: "Humidity",
                    value: "\(weather.current.humidity)%"
                )
                
                WeatherDetailItem(
                    icon: "wind",
                    label: "Wind",
                    value: "\(Int(viewModel.getWindSpeed(weather.current.windKph, weather.current.windMph))) \(viewModel.getWindUnit())"
                )
            }
            .padding(.top)
        }
        .padding(.vertical)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
    }
}

#Preview {
    LocationView()
}

