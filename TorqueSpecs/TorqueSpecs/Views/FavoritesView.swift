//
//  FavoritesView.swift
//  TorqueSpecs
//
//  Displays favorite torque specifications

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedSpec: SpecDetailData?
    
    // Get all favorite specs from DataManager
    private var favoriteSpecs: [(vehicle: Vehicle, component: Component, spec: TorqueSpec)] {
        return dataManager.getAllFavoriteSpecs()
    }
    
    var body: some View {
        NavigationView {
            Group {
                if favoriteSpecs.isEmpty {
                    emptyStateView
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favorites")
            .toolbar {
                if !favoriteSpecs.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Text("\(favoriteSpecs.count) \(favoriteSpecs.count == 1 ? "item" : "items")")
                            .foregroundColor(.secondary)
                            .font(.subheadline)
                    }
                }
            }
            .sheet(item: $selectedSpec) { data in
                SpecDetailSheet(
                    spec: data.spec,
                    vehicle: data.vehicle,
                    component: data.component,
                    onToggleFavorite: {
                        dataManager.toggleSpecFavorite(
                            vehicleId: data.vehicle.id,
                            componentId: data.component.id,
                            specId: data.spec.id
                        )
                    }
                )
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.slash")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("No Favorites Yet")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Tap the star icon on any torque spec to add it to your favorites")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }
    
    private var favoritesList: some View {
        List {
            ForEach(favoriteSpecs, id: \.spec.id) { item in
                Button(action: {
                    selectedSpec = SpecDetailData(
                        vehicle: item.vehicle,
                        component: item.component,
                        spec: item.spec
                    )
                }) {
                    FavoriteSpecRow(
                        spec: item.spec,
                        vehicle: item.vehicle,
                        component: item.component,
                        onToggleFavorite: {
                            dataManager.toggleSpecFavorite(
                                vehicleId: item.vehicle.id,
                                componentId: item.component.id,
                                specId: item.spec.id
                            )
                        }
                    )
                }
            }
        }
    }
}

// Helper struct to make the spec detail sheet data Identifiable
struct SpecDetailData: Identifiable {
    let vehicle: Vehicle
    let component: Component
    let spec: TorqueSpec
    
    var id: UUID { spec.id }
}

// Custom row view for favorite specs
private struct FavoriteSpecRow: View {
    let spec: TorqueSpec
    let vehicle: Vehicle
    let component: Component
    let onToggleFavorite: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(spec.description)
                    .font(.headline)
                
                Text("\(vehicle.make) \(vehicle.model) (\(vehicle.year)) • \(component.name)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Label(spec.formattedTorque, systemImage: "bolt.fill")
                    if let notes = spec.notes, !notes.isEmpty {
                        Text("•")
                        Text(notes)
                    }
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button(action: onToggleFavorite) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
            }
            .buttonStyle(BorderlessButtonStyle())
        }
        .padding(.vertical, 4)
    }
}

struct FavoritesView_Previews: PreviewProvider {
    static var previews: some View {
        FavoritesView()
            .environmentObject(DataManager())
    }
}
