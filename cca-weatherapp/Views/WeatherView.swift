import SwiftUI

struct WeatherView: View {
    let currentWeather: CurrentWeatherResponse
    let forecast: ForecastResponse?
    let viewModel: WeatherViewModel
    @StateObject private var favoritesViewModel = FavoritesViewModel()
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                CurrentWeatherSection(
                    weather: currentWeather, 
                    viewModel: viewModel,
                    favoritesViewModel: favoritesViewModel
                )
                
                if let forecast = forecast {
                    ForecastSection(forecast: forecast, viewModel: viewModel)
                }
            }
            .padding()
        }
    }
}

struct CurrentWeatherSection: View {
    let weather: CurrentWeatherResponse
    let viewModel: WeatherViewModel
    let favoritesViewModel: FavoritesViewModel
    @State private var isFavorite = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(spacing: 4) {
                    Text(weather.location.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(weather.location.country)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.title2)
                        .foregroundColor(isFavorite ? .yellow : .gray)
                }
            }
            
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
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .onAppear {
            checkFavoriteStatus()
        }
    }
    
    private func checkFavoriteStatus() {
        guard let lat = weather.location.lat, let lon = weather.location.lon else {
            isFavorite = false
            return
        }
        isFavorite = favoritesViewModel.isFavorite(
            name: weather.location.name,
            latitude: lat,
            longitude: lon
        )
    }
    
    private func toggleFavorite() {
        guard let lat = weather.location.lat, let lon = weather.location.lon else {
            return
        }
        
        let favorite = FavoriteLocation(
            name: weather.location.name,
            latitude: lat,
            longitude: lon,
            country: weather.location.country
        )
        
        if isFavorite {
            favoritesViewModel.removeFavorite(favorite)
        } else {
            favoritesViewModel.addFavorite(favorite)
        }
        
        isFavorite.toggle()
    }
}

struct ForecastSection: View {
    let forecast: ForecastResponse
    let viewModel: WeatherViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("3-Day Forecast")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            ForEach(forecast.forecast.forecastday, id: \.date) { day in
                ForecastDayRow(day: day, viewModel: viewModel)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
}

struct ForecastDayRow: View {
    let day: ForecastDay
    let viewModel: WeatherViewModel
    
    var body: some View {
        HStack {
            Text(formatDate(day.date))
                .font(.headline)
                .frame(width: 100, alignment: .leading)
            
            AsyncImage(url: URL(string: "https:\(day.day.condition.icon)")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } placeholder: {
                ProgressView()
            }
            .frame(width: 40, height: 40)
            
            Spacer()
            
            Text("\(Int(viewModel.getTemperature(day.day.mintempC, day.day.mintempF)))° / \(Int(viewModel.getTemperature(day.day.maxtempC, day.day.maxtempF)))°")
                .font(.body)
        }
        .padding(.vertical, 8)
    }
    
    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: dateString) {
            formatter.dateFormat = "EEEE"
            return formatter.string(from: date)
        }
        return dateString
    }
}

struct WeatherDetailItem: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
        }
    }
}

#Preview {
    WeatherView(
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


