//
//  VehicleDetailView.swift
//  TorqueSpecs
//
//  Shows components for a selected vehicle
//

import SwiftUI

struct VehicleDetailView: View {
    @EnvironmentObject var dataManager: DataManager
    let vehicle: Vehicle
    @State private var showingAddComponent = false

    var body: some View {
        List {
            if vehicle.components.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "gearshape.2")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)

                    Text("No components yet")
                        .font(.title3)
                        .foregroundColor(.secondary)

                    Text("Tap the + button to add components")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
                .listRowBackground(Color.clear)
            } else {
                ForEach(vehicle.components) { component in
                    NavigationLink(destination: ComponentDetailView(vehicle: vehicle, component: component)) {
                        ComponentRow(component: component)
                    }
                }
            }
        }
        .navigationTitle(vehicle.displayName)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddComponent = true }) {
                    Image(systemName: AppConstants.Icons.add)
                }
            }
        }
        .sheet(isPresented: $showingAddComponent) {
            AddComponentSheet(vehicleId: vehicle.id)
        }
        .onAppear {
            dataManager.updateLastAccessed(vehicleId: vehicle.id)
        }
    }
}

struct ComponentRow: View {
    let component: Component

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: component.category.iconName)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(component.name)
                    .font(.headline)

                Text("\(component.specs.count) spec\(component.specs.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 8)
    }
}

struct AddComponentSheet: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) var dismiss

    let vehicleId: UUID

    @State private var name = ""
    @State private var category: ComponentCategory = .engine

    var body: some View {
        NavigationView {
            Form {
                Section("Component Information") {
                    TextField("Name", text: $name)
                        .autocapitalization(.words)

                    Picker("Category", selection: $category) {
                        ForEach(ComponentCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.iconName)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }
                }

                Section {
                    HStack {
                        Image(systemName: category.iconName)
                            .font(.title)
                            .foregroundColor(.blue)

                        Text(name.isEmpty ? "Component Preview" : name)
                            .font(.headline)
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("Add Component")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let component = Component(
                            name: name,
                            category: category,
                            icon: category.iconName
                        )
                        dataManager.addComponent(to: vehicleId, component: component)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
