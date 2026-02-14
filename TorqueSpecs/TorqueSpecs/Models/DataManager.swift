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

        // Write debug info to a file
        if let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let debugFile = docsDir.appendingPathComponent("debug.txt")
            let debugInfo = "DataManager init at \(Date())\n"
            try? debugInfo.write(to: debugFile, atomically: true, encoding: .utf8)
        }

        // Load data from disk
        loadData()
    }

    // MARK: - Load/Save

    func loadData() {
        NSLog("🚀 TorqueSpecs: loadData() started")
        // Check if persisted data exists
        if FileManager.default.fileExists(atPath: fileURL.path) {
            NSLog("📄 TorqueSpecs: Found existing vehicles.json at: %@", fileURL.path)
            do {
                let data = try Data(contentsOf: fileURL)
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                self.vehicleData = try decoder.decode(VehicleData.self, from: data)
                NSLog("✅ TorqueSpecs: Loaded data from: %@", fileURL.path)
                NSLog("📊 TorqueSpecs: Loaded %ld vehicles", self.vehicleData.vehicles.count)
                return
            } catch {
                NSLog("⚠️ TorqueSpecs: Could not decode existing file: %@", error.localizedDescription)
                NSLog("🔄 TorqueSpecs: Falling back to sample data from bundle")
            }
        } else {
            NSLog("📦 TorqueSpecs: No persisted data found, loading from bundle")
        }

        // No valid persisted data - load from bundle
        loadSampleDataFromBundle()
        NSLog("💾 TorqueSpecs: Saving data to disk after loading from bundle")
        saveData()
    }

    private func loadSampleDataFromBundle() {
        var debugLog = "loadSampleDataFromBundle() called\n"
        debugLog += "Bundle path: \(Bundle.main.bundlePath)\n"

        // Try multiple methods to find the file
        var url: URL?

        // Method 1: Standard resource lookup
        url = Bundle.main.url(forResource: "vehicles_sample", withExtension: "json")
        if url == nil {
            debugLog += "Method 1 failed\n"

            // Method 2: Direct path construction
            url = Bundle.main.bundleURL.appendingPathComponent("vehicles_sample.json")
            if !FileManager.default.fileExists(atPath: url!.path) {
                debugLog += "Method 2 failed - file doesn't exist at \(url!.path)\n"
                url = nil
            } else {
                debugLog += "Method 2 succeeded: \(url!.path)\n"
            }
        } else {
            debugLog += "Method 1 succeeded: \(url!.path)\n"
        }

        guard let fileURL = url else {
            debugLog += "ERROR: Could not find vehicles_sample.json in bundle\n"
            if let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
                let debugFile = docsDir.appendingPathComponent("debug.txt")
                try? debugLog.write(to: debugFile, atomically: true, encoding: .utf8)
            }
            return
        }

        do {
            debugLog += "Found bundle file at: \(fileURL.path)\n"
            let data = try Data(contentsOf: fileURL)
            debugLog += "File size: \(data.count) bytes\n"
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let loadedData = try decoder.decode(VehicleData.self, from: data)
            self.vehicleData = loadedData
            debugLog += "SUCCESS: Loaded \(loadedData.vehicles.count) vehicles\n"
        } catch {
            debugLog += "ERROR: Failed to load - \(error.localizedDescription)\n"
            debugLog += "Full error: \(String(describing: error))\n"
        }

        // Write debug log to file
        if let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let debugFile = docsDir.appendingPathComponent("debug.txt")
            try? debugLog.write(to: debugFile, atomically: true, encoding: .utf8)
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

}
