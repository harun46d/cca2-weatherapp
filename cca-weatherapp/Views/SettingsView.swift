import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsViewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss
    
    init(settingsViewModel: SettingsViewModel? = nil) {
        if let viewModel = settingsViewModel {
            _settingsViewModel = ObservedObject(wrappedValue: viewModel)
        } else {
            _settingsViewModel = ObservedObject(wrappedValue: SettingsViewModel())
        }
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Temperature Unit")) {
                    Picker("Temperature", selection: Binding(
                        get: { settingsViewModel.units.temperatureUnit },
                        set: { settingsViewModel.setTemperatureUnit($0) }
                    )) {
                        ForEach(TemperatureUnit.allCases, id: \.self) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                }
                
                Section(header: Text("Wind Unit")) {
                    Picker("Wind Speed", selection: Binding(
                        get: { settingsViewModel.units.windUnit },
                        set: { settingsViewModel.setWindUnit($0) }
                    )) {
                        ForEach(WindUnit.allCases, id: \.self) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}

