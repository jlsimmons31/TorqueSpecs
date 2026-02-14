//
//  ComponentDetailView.swift
//  TorqueSpecs
//
//  Primary shop-use view displaying torque specs for a component
//

import SwiftUI

struct ComponentDetailView: View {
    @EnvironmentObject var dataManager: DataManager
    let vehicle: Vehicle
    let component: Component
    @State private var showingAddSpec = false
    @State private var selectedSpec: TorqueSpec?
    @State private var searchText = ""

    var filteredSpecs: [TorqueSpec] {
        if searchText.isEmpty {
            return component.specs.sorted { (a, b) in
                // Sort: favorites first, then alphabetical
                if a.isFavorite != b.isFavorite {
                    return a.isFavorite
                }
                return a.description < b.description
            }
        } else {
            return component.specs.filter { spec in
                spec.description.localizedCaseInsensitiveContains(searchText) ||
                spec.tags.contains { $0.localizedCaseInsensitiveContains(searchText) } ||
                spec.notes?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            if component.specs.isEmpty {
                Spacer()

                VStack(spacing: 16) {
                    Image(systemName: "wrench.and.screwdriver")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)

                    Text("No torque specs yet")
                        .font(.title3)
                        .foregroundColor(.secondary)

                    Text("Tap the + button to add torque specifications")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredSpecs) { spec in
                            TorqueSpecRow(
                                spec: spec,
                                onToggleFavorite: {
                                    dataManager.toggleSpecFavorite(
                                        vehicleId: vehicle.id,
                                        componentId: component.id,
                                        specId: spec.id
                                    )
                                },
                                onTap: {
                                    selectedSpec = spec
                                }
                            )
                        }
                    }
                    .padding()
                }
                .searchable(text: $searchText, prompt: "Search specs")
            }
        }
        .navigationTitle(component.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddSpec = true }) {
                    Image(systemName: AppConstants.Icons.add)
                }
            }
        }
        .sheet(isPresented: $showingAddSpec) {
            AddTorqueSpecSheet(vehicleId: vehicle.id, componentId: component.id)
        }
        .sheet(item: $selectedSpec) { spec in
            SpecDetailSheet(
                spec: spec,
                vehicle: vehicle,
                component: component,
                onToggleFavorite: {
                    dataManager.toggleSpecFavorite(
                        vehicleId: vehicle.id,
                        componentId: component.id,
                        specId: spec.id
                    )
                }
            )
        }
    }
}

struct AddTorqueSpecSheet: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss

    let vehicleId: UUID
    let componentId: UUID

    @State private var description = ""
    @State private var torqueValue = ""
    @State private var unit: TorqueUnit = .ftLb
    @State private var additionalInfo = ""
    @State private var sequence = ""
    @State private var notes = ""
    @State private var selectedTags: Set<String> = []

    let availableTags = ["critical", "maintenance", "head", "oil change", "wheels", "brakes", "suspension"]

    var body: some View {
        NavigationView {
            Form {
                Section("Basic Information") {
                    TextField("Description (e.g., Oil drain plug)", text: $description)
                        .autocapitalization(.sentences)

                    HStack {
                        TextField("Value", text: $torqueValue)
                            .keyboardType(.decimalPad)

                        Picker("Unit", selection: $unit) {
                            ForEach(TorqueUnit.allCases, id: \.self) { unit in
                                Text(unit.rawValue).tag(unit)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                Section("Additional Details") {
                    TextField("Additional Info (e.g., Use new crush washer)", text: $additionalInfo)
                        .autocapitalization(.sentences)

                    TextField("Tightening Sequence", text: $sequence)
                        .autocapitalization(.sentences)

                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .autocapitalization(.sentences)
                }

                Section("Tags") {
                    FlowLayout(spacing: 8) {
                        ForEach(availableTags, id: \.self) { tag in
                            Button(action: {
                                if selectedTags.contains(tag) {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                            }) {
                                Text(tag)
                                    .font(.system(size: 14, weight: .medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(selectedTags.contains(tag) ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(selectedTags.contains(tag) ? .white : .primary)
                                    .cornerRadius(8)
                            }
                        }
                    }
                }

                if !description.isEmpty && !torqueValue.isEmpty {
                    Section("Preview") {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(description)
                                    .font(.headline)

                                if !additionalInfo.isEmpty {
                                    Text(additionalInfo)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }

                            Spacer()

                            VStack(alignment: .trailing) {
                                Text(torqueValue)
                                    .font(.system(size: 28, weight: .bold, design: .rounded))

                                Text(unit.rawValue)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Add Torque Spec")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if let value = Double(torqueValue) {
                            let spec = TorqueSpec(
                                description: description,
                                torqueValue: value,
                                unit: unit,
                                additionalInfo: additionalInfo.isEmpty ? nil : additionalInfo,
                                sequence: sequence.isEmpty ? nil : sequence,
                                notes: notes.isEmpty ? nil : notes,
                                tags: Array(selectedTags)
                            )
                            dataManager.addSpec(to: vehicleId, componentId: componentId, spec: spec)
                            dismiss()
                        }
                    }
                    .disabled(description.isEmpty || torqueValue.isEmpty)
                }
            }
        }
    }
}
