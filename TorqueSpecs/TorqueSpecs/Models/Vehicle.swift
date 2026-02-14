//
//  Vehicle.swift
//  TorqueSpecs
//
//  Core data models for the TorqueSpecs app
//

import Foundation

// MARK: - Vehicle
struct Vehicle: Identifiable, Codable {
    let id: UUID
    var make: String
    var model: String
    var year: Int
    var color: String?
    var nickname: String?
    var imageURL: String?
    var isFavorite: Bool
    var lastAccessed: Date?
    var components: [Component]

    init(id: UUID = UUID(), make: String, model: String, year: Int, color: String? = nil, nickname: String? = nil, imageURL: String? = nil, isFavorite: Bool = false, lastAccessed: Date? = nil, components: [Component] = []) {
        self.id = id
        self.make = make
        self.model = model
        self.year = year
        self.color = color
        self.nickname = nickname
        self.imageURL = imageURL
        self.isFavorite = isFavorite
        self.lastAccessed = lastAccessed
        self.components = components
    }

    var displayName: String {
        if let nickname = nickname {
            return "\(nickname) (\(year) \(make) \(model))"
        }
        return "\(year) \(make) \(model)"
    }
}

// MARK: - Component
struct Component: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: ComponentCategory
    var icon: String
    var specs: [TorqueSpec]

    init(id: UUID = UUID(), name: String, category: ComponentCategory, icon: String, specs: [TorqueSpec] = []) {
        self.id = id
        self.name = name
        self.category = category
        self.icon = icon
        self.specs = specs
    }
}

// MARK: - TorqueSpec
struct TorqueSpec: Identifiable, Codable {
    let id: UUID
    var description: String
    var torqueValue: Double
    var unit: TorqueUnit
    var additionalInfo: String?
    var sequence: String?
    var notes: String?
    var tags: [String]
    var isFavorite: Bool

    init(id: UUID = UUID(), description: String, torqueValue: Double, unit: TorqueUnit, additionalInfo: String? = nil, sequence: String? = nil, notes: String? = nil, tags: [String] = [], isFavorite: Bool = false) {
        self.id = id
        self.description = description
        self.torqueValue = torqueValue
        self.unit = unit
        self.additionalInfo = additionalInfo
        self.sequence = sequence
        self.notes = notes
        self.tags = tags
        self.isFavorite = isFavorite
    }

    var formattedTorque: String {
        return "\(Int(torqueValue)) \(unit.rawValue)"
    }
}

// MARK: - ComponentCategory
enum ComponentCategory: String, Codable, CaseIterable {
    case engine = "Engine"
    case transmission = "Transmission"
    case suspension = "Suspension"
    case brakes = "Brakes"
    case wheels = "Wheels"
    case drivetrain = "Drivetrain"
    case electrical = "Electrical"
    case body = "Body"
    case other = "Other"

    var iconName: String {
        switch self {
        case .engine: return "engine.combustion"
        case .transmission: return "gearshape.2"
        case .suspension: return "car.side.rear.and.collision.and.car.side.front"
        case .brakes: return "brake.signal"
        case .wheels: return "tire"
        case .drivetrain: return "gearshift.layout.sixspeed"
        case .electrical: return "bolt.fill"
        case .body: return "car"
        case .other: return "wrench.and.screwdriver"
        }
    }
}

// MARK: - TorqueUnit
enum TorqueUnit: String, Codable, CaseIterable {
    case ftLb = "ft-lb"
    case inLb = "in-lb"
    case nm = "Nm"

    // Conversion factors to Nm
    var toNm: Double {
        switch self {
        case .ftLb: return 1.35582
        case .inLb: return 0.112985
        case .nm: return 1.0
        }
    }

    // Convert from this unit to target unit
    func convert(value: Double, to target: TorqueUnit) -> Double {
        let inNm = value * self.toNm
        return inNm / target.toNm
    }
}

// MARK: - VehicleData (Root container)
struct VehicleData: Codable {
    var vehicles: [Vehicle]
    var metadata: Metadata

    struct Metadata: Codable {
        var version: String
        var lastModified: Date
    }

    init(vehicles: [Vehicle] = [], metadata: Metadata = Metadata(version: "1.0", lastModified: Date())) {
        self.vehicles = vehicles
        self.metadata = metadata
    }
}
