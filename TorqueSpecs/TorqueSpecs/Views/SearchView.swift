//
//  SearchView.swift
//  TorqueSpecs
//
//  Global search across all vehicles and torque specs
//

import SwiftUI

struct SearchView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var searchText = ""
    @State private var selectedSpec: SpecDetailData?

    var searchResults: [(vehicle: Vehicle, component: Component, spec: TorqueSpec)] {
        dataManager.searchSpecs(query: searchText)
    }

    var body: some View {
        NavigationView {
            Group {
                if searchText.isEmpty {
                    emptyStateView
                } else if searchResults.isEmpty {
                    noResultsView
                } else {
                    searchResultsList
                }
            }
            .navigationTitle("Search")
            .searchable(text: $searchText, prompt: "Search torque specs...")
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
            Image(systemName: "magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("Search Torque Specs")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Enter keywords to search across all vehicles, components, and specifications")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }

    private var noResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            Text("No Results Found")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Try different keywords or check your spelling")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
    }

    private var searchResultsList: some View {
        List {
            ForEach(searchResults, id: \.spec.id) { item in
                Button(action: {
                    selectedSpec = SpecDetailData(
                        vehicle: item.vehicle,
                        component: item.component,
                        spec: item.spec
                    )
                }) {
                    SearchResultRow(
                        spec: item.spec,
                        vehicle: item.vehicle,
                        component: item.component
                    )
                }
            }
        }
    }
}

// Custom row view for search results
private struct SearchResultRow: View {
    let spec: TorqueSpec
    let vehicle: Vehicle
    let component: Component

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(spec.description)
                .font(.headline)

            Text("\(vehicle.make) \(vehicle.model) (\(vehicle.year)) • \(component.name)")
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Label(spec.formattedTorque, systemImage: "bolt.fill")
                if spec.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        SearchView()
            .environmentObject(DataManager())
    }
}
