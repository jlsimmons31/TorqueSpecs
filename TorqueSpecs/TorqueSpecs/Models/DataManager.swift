//
//  DataManager.swift
//  TorqueSpecs
//
//  Manages loading and saving vehicle data from JSON
//

import Foundation
import Combine

class DataManager: ObservableObject {
    @Published var vehicleData: VehicleData

    private let fileName = "vehicles.json"
    private var fileURL: URL {
        let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documentsDirectory.appendingPathComponent(fileName)
    }

    init() {
        // Initialize with empty data
        self.vehicleData = VehicleData()

        // Load data from disk
        loadData()
    }

    // MARK: - Load/Save

    func loadData() {
        do {
            let data = try Data(contentsOf: fileURL)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            self.vehicleData = try decoder.decode(VehicleData.self, from: data)
            print("✅ Loaded data from: \(fileURL.path)")
        } catch {
            print("⚠️ Could not load data: \(error.localizedDescription)")
            print("📁 Expected file at: \(fileURL.path)")

            // Create initial sample data if file doesn't exist
            if !FileManager.default.fileExists(atPath: fileURL.path) {
                createSampleData()
                saveData()
            }
        }
    }

    func saveData() {
        do {
            // Update metadata
            vehicleData.metadata.lastModified = Date()

            // Encode with pretty printing
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

            let data = try encoder.encode(vehicleData)
            try data.write(to: fileURL, options: .atomic)

            print("✅ Saved data to: \(fileURL.path)")
        } catch {
            print("❌ Failed to save data: \(error.localizedDescription)")
        }
    }

    // MARK: - Vehicle Operations

    func addVehicle(_ vehicle: Vehicle) {
        vehicleData.vehicles.append(vehicle)
        saveData()
    }

    func updateVehicle(_ vehicle: Vehicle) {
        if let index = vehicleData.vehicles.firstIndex(where: { $0.id == vehicle.id }) {
            vehicleData.vehicles[index] = vehicle
            saveData()
        }
    }

    func deleteVehicle(_ vehicle: Vehicle) {
        vehicleData.vehicles.removeAll { $0.id == vehicle.id }
        saveData()
    }

    func updateLastAccessed(vehicleId: UUID) {
        if let index = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }) {
            vehicleData.vehicles[index].lastAccessed = Date()
            saveData()
        }
    }

    func toggleVehicleFavorite(vehicleId: UUID) {
        if let index = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }) {
            vehicleData.vehicles[index].isFavorite.toggle()
            saveData()
        }
    }

    // MARK: - Component Operations

    func addComponent(to vehicleId: UUID, component: Component) {
        if let index = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }) {
            vehicleData.vehicles[index].components.append(component)
            saveData()
        }
    }

    func updateComponent(in vehicleId: UUID, component: Component) {
        if let vehicleIndex = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }),
           let componentIndex = vehicleData.vehicles[vehicleIndex].components.firstIndex(where: { $0.id == component.id }) {
            vehicleData.vehicles[vehicleIndex].components[componentIndex] = component
            saveData()
        }
    }

    func deleteComponent(from vehicleId: UUID, component: Component) {
        if let index = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }) {
            vehicleData.vehicles[index].components.removeAll { $0.id == component.id }
            saveData()
        }
    }

    // MARK: - Spec Operations

    func toggleSpecFavorite(vehicleId: UUID, componentId: UUID, specId: UUID) {
        if let vehicleIndex = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }),
           let componentIndex = vehicleData.vehicles[vehicleIndex].components.firstIndex(where: { $0.id == componentId }),
           let specIndex = vehicleData.vehicles[vehicleIndex].components[componentIndex].specs.firstIndex(where: { $0.id == specId }) {
            vehicleData.vehicles[vehicleIndex].components[componentIndex].specs[specIndex].isFavorite.toggle()
            saveData()
        }
    }

    func addSpec(to vehicleId: UUID, componentId: UUID, spec: TorqueSpec) {
        if let vehicleIndex = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }),
           let componentIndex = vehicleData.vehicles[vehicleIndex].components.firstIndex(where: { $0.id == componentId }) {
            vehicleData.vehicles[vehicleIndex].components[componentIndex].specs.append(spec)
            saveData()
        }
    }

    func updateSpec(in vehicleId: UUID, componentId: UUID, spec: TorqueSpec) {
        if let vehicleIndex = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }),
           let componentIndex = vehicleData.vehicles[vehicleIndex].components.firstIndex(where: { $0.id == componentId }),
           let specIndex = vehicleData.vehicles[vehicleIndex].components[componentIndex].specs.firstIndex(where: { $0.id == spec.id }) {
            vehicleData.vehicles[vehicleIndex].components[componentIndex].specs[specIndex] = spec
            saveData()
        }
    }

    func deleteSpec(from vehicleId: UUID, componentId: UUID, specId: UUID) {
        if let vehicleIndex = vehicleData.vehicles.firstIndex(where: { $0.id == vehicleId }),
           let componentIndex = vehicleData.vehicles[vehicleIndex].components.firstIndex(where: { $0.id == componentId }) {
            vehicleData.vehicles[vehicleIndex].components[componentIndex].specs.removeAll { $0.id == specId }
            saveData()
        }
    }

    // MARK: - Query Operations

    func getAllFavoriteSpecs() -> [(vehicle: Vehicle, component: Component, spec: TorqueSpec)] {
        var favorites: [(Vehicle, Component, TorqueSpec)] = []

        for vehicle in vehicleData.vehicles {
            for component in vehicle.components {
                for spec in component.specs where spec.isFavorite {
                    favorites.append((vehicle, component, spec))
                }
            }
        }

        return favorites
    }

    func searchSpecs(query: String) -> [(vehicle: Vehicle, component: Component, spec: TorqueSpec)] {
        guard !query.isEmpty else { return [] }

        let lowercasedQuery = query.lowercased()
        var results: [(Vehicle, Component, TorqueSpec)] = []

        for vehicle in vehicleData.vehicles {
            for component in vehicle.components {
                for spec in component.specs {
                    // Search in description, tags, notes, and additional info
                    let matchesDescription = spec.description.lowercased().contains(lowercasedQuery)
                    let matchesTags = spec.tags.contains { $0.lowercased().contains(lowercasedQuery) }
                    let matchesNotes = spec.notes?.lowercased().contains(lowercasedQuery) ?? false
                    let matchesAdditionalInfo = spec.additionalInfo?.lowercased().contains(lowercasedQuery) ?? false
                    let matchesComponent = component.name.lowercased().contains(lowercasedQuery)
                    let matchesVehicle = vehicle.displayName.lowercased().contains(lowercasedQuery)

                    if matchesDescription || matchesTags || matchesNotes || matchesAdditionalInfo || matchesComponent || matchesVehicle {
                        results.append((vehicle, component, spec))
                    }
                }
            }
        }

        // Sort: favorites first, then alphabetical
        return results.sorted { (a: (vehicle: Vehicle, component: Component, spec: TorqueSpec), b: (vehicle: Vehicle, component: Component, spec: TorqueSpec)) in
            if a.spec.isFavorite != b.spec.isFavorite {
                return a.spec.isFavorite
            }
            return a.spec.description < b.spec.description
        }
    }

    // MARK: - Sample Data

    private func createSampleData() {
        // Create a sample vehicle with common torque specs
        let sampleSpecs = [
            TorqueSpec(
                description: "Oil drain plug",
                torqueValue: 30,
                unit: .ftLb,
                additionalInfo: "Use new crush washer",
                tags: ["maintenance", "oil change"]
            ),
            TorqueSpec(
                description: "Oil filter",
                torqueValue: 18,
                unit: .ftLb,
                additionalInfo: "Hand-tighten plus 3/4 turn",
                tags: ["maintenance", "oil change"]
            )
        ]

        let engineComponent = Component(
            name: "Engine",
            category: .engine,
            icon: "engine.combustion",
            specs: sampleSpecs
        )

        let wheelSpecs = [
            TorqueSpec(
                description: "Wheel lug nuts",
                torqueValue: 80,
                unit: .ftLb,
                sequence: "Tighten in star pattern",
                notes: "Re-torque after 50 miles",
                tags: ["wheels", "critical"],
                isFavorite: true
            )
        ]

        let wheelsComponent = Component(
            name: "Wheels",
            category: .wheels,
            icon: "tire",
            specs: wheelSpecs
        )

        let sampleVehicle = Vehicle(
            make: "Sample",
            model: "Vehicle",
            year: 2020,
            nickname: "Example Car",
            isFavorite: true,
            components: [engineComponent, wheelsComponent]
        )

        vehicleData.vehicles.append(sampleVehicle)
        print("✅ Created sample data")
    }
}
