//
//  TorqueSpecRow.swift
//  TorqueSpecs
//
//  Reusable row component for displaying torque specs
//

import SwiftUI

struct TorqueSpecRow: View {
    let spec: TorqueSpec
    let vehicle: Vehicle?
    let component: Component?
    let showContext: Bool
    let onToggleFavorite: () -> Void
    let onTap: () -> Void

    init(spec: TorqueSpec, vehicle: Vehicle? = nil, component: Component? = nil, showContext: Bool = false, onToggleFavorite: @escaping () -> Void, onTap: @escaping () -> Void) {
        self.spec = spec
        self.vehicle = vehicle
        self.component = component
        self.showContext = showContext
        self.onToggleFavorite = onToggleFavorite
        self.onTap = onTap
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                // Context (for favorites/search views)
                if showContext {
                    if let vehicle = vehicle, let component = component {
                        Text("\(vehicle.displayName) • \(component.name)")
                            .font(.system(size: AppConstants.Typography.captionSize))
                            .foregroundColor(.secondary)
                    }
                }

                HStack(alignment: .center, spacing: 12) {
                    // Favorite button
                    Button(action: onToggleFavorite) {
                        Image(systemName: spec.isFavorite ? AppConstants.Icons.favorite : AppConstants.Icons.notFavorite)
                            .foregroundColor(spec.isFavorite ? AppConstants.Colors.favoriteYellow : .gray)
                            .font(.system(size: 20))
                            .frame(minWidth: AppConstants.Spacing.minimumTapTarget, minHeight: AppConstants.Spacing.minimumTapTarget)
                    }
                    .buttonStyle(PlainButtonStyle())

                    // Main content
                    VStack(alignment: .leading, spacing: 4) {
                        Text(spec.description)
                            .font(.system(size: AppConstants.Typography.specDescriptionSize, weight: AppConstants.Typography.specDescriptionWeight))
                            .foregroundColor(.primary)

                        if let additionalInfo = spec.additionalInfo {
                            Text(additionalInfo)
                                .font(.system(size: AppConstants.Typography.additionalInfoSize))
                                .foregroundColor(.secondary)
                        }

                        // Tags
                        if !spec.tags.isEmpty {
                            HStack(spacing: 4) {
                                ForEach(spec.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.system(size: 12, weight: .medium))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(tagColor(for: tag))
                                        .foregroundColor(.white)
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }

                    Spacer()

                    // Torque value - LARGE and BOLD
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Int(spec.torqueValue))")
                            .font(.system(size: AppConstants.Typography.torqueValueSize, weight: AppConstants.Typography.torqueValueWeight, design: .rounded))
                            .foregroundColor(.primary)

                        Text(spec.unit.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(AppConstants.Spacing.cardPadding)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }

    private func tagColor(for tag: String) -> Color {
        switch tag.lowercased() {
        case "critical": return AppConstants.Colors.criticalRed
        case "maintenance": return .green
        case "head": return .purple
        default: return .gray
        }
    }
}

struct TorqueSpecRow_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 12) {
            TorqueSpecRow(
                spec: TorqueSpec(
                    description: "Cylinder head bolts",
                    torqueValue: 22,
                    unit: .ftLb,
                    additionalInfo: "Then +90° turn",
                    tags: ["critical", "head"],
                    isFavorite: true
                ),
                onToggleFavorite: {},
                onTap: {}
            )

            TorqueSpecRow(
                spec: TorqueSpec(
                    description: "Oil drain plug",
                    torqueValue: 30,
                    unit: .ftLb,
                    additionalInfo: "Use new crush washer",
                    tags: ["maintenance"],
                    isFavorite: false
                ),
                onToggleFavorite: {},
                onTap: {}
            )
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
