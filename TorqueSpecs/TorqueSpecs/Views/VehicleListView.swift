//
//  VehicleListView.swift
//  TorqueSpecs
//
//  Main view showing list of all vehicles
//

import SwiftUI

struct VehicleListView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var searchText = ""
    @State private var showingAddVehicle = false

    var filteredVehicles: [Vehicle] {
        let vehicles = dataManager.vehicleData.vehicles

        if searchText.isEmpty {
            return vehicles.sorted { (a, b) in
                // Sort: favorites first, then recent, then alphabetical
                if a.isFavorite != b.isFavorite {
                    return a.isFavorite
                }
                if let aDate = a.lastAccessed, let bDate = b.lastAccessed {
                    return aDate > bDate
                }
                if a.lastAccessed != nil {
                    return true
                }
                if b.lastAccessed != nil {
                    return false
                }
                return a.displayName < b.displayName
            }
        } else {
            return vehicles.filter { vehicle in
                vehicle.displayName.localizedCaseInsensitiveContains(searchText) ||
                vehicle.make.localizedCaseInsensitiveContains(searchText) ||
                vehicle.model.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationView {
            List {
                if filteredVehicles.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "car.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)

                        Text(searchText.isEmpty ? "No vehicles yet" : "No vehicles found")
                            .font(.title3)
                            .foregroundColor(.secondary)

                        if searchText.isEmpty {
                            Text("Tap the + button to add your first vehicle")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 60)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredVehicles) { vehicle in
                        NavigationLink(destination: VehicleDetailView(vehicle: vehicle)) {
                            VehicleRow(vehicle: vehicle)
                        }
                    }
                    .onDelete(perform: deleteVehicles)
                }
            }
            .navigationTitle("Vehicles")
            .searchable(text: $searchText, prompt: "Search vehicles")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddVehicle = true }) {
                        Image(systemName: AppConstants.Icons.add)
                            .font(.title2)
                    }
                }

                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingAddVehicle) {
                AddVehicleSheet()
            }
        }
    }

    private func deleteVehicles(at offsets: IndexSet) {
        for index in offsets {
            let vehicle = filteredVehicles[index]
            dataManager.deleteVehicle(vehicle)
        }
    }
}

struct VehicleRow: View {
    @EnvironmentObject var dataManager: DataManager
    let vehicle: Vehicle

    var body: some View {
        HStack(spacing: 16) {
            // Vehicle image
            if let imageURLString = vehicle.imageURL, let imageURL = URL(string: imageURLString) {
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 80, height: 60)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    case .failure:
                        Image(systemName: "car.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 60)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                // Fallback icon if no image URL
                Image(systemName: "car.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60, height: 60)
                    .foregroundColor(.gray.opacity(0.3))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(vehicle.displayName)
                    .font(.headline)

                HStack {
                    Text("\(vehicle.components.count) component\(vehicle.components.count == 1 ? "" : "s")")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let lastAccessed = vehicle.lastAccessed {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(lastAccessed, style: .relative)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            // Favorite toggle
            Button(action: {
                dataManager.toggleVehicleFavorite(vehicleId: vehicle.id)
            }) {
                Image(systemName: vehicle.isFavorite ? "star.fill" : "star")
                    .foregroundColor(vehicle.isFavorite ? AppConstants.Colors.favoriteYellow : .gray)
                    .font(.title3)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}

struct AddVehicleSheet: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss

    @State private var make = ""
    @State private var model = ""
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var nickname = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Vehicle Information") {
                    TextField("Make", text: $make)
                    TextField("Model", text: $model)
                    Picker("Year", selection: $year) {
                        ForEach((1980...Calendar.current.component(.year, from: Date()) + 1).reversed(), id: \.self) { year in
                            Text(String(year)).tag(year)
                        }
                    }
                }

                Section("Optional") {
                    TextField("Nickname", text: $nickname)
                }
            }
            .navigationTitle("Add Vehicle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let vehicle = Vehicle(
                            make: make,
                            model: model,
                            year: year,
                            nickname: nickname.isEmpty ? nil : nickname
                        )
                        dataManager.addVehicle(vehicle)
                        dismiss()
                    }
                    .disabled(make.isEmpty || model.isEmpty)
                }
            }
        }
    }
}
