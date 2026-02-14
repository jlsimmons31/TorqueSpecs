//
//  SpecDetailSheet.swift
//  TorqueSpecs
//
//  Full-screen detail view for a torque spec
//

import SwiftUI

struct SpecDetailSheet: View {
    let spec: TorqueSpec
    let vehicle: Vehicle
    let component: Component
    let onToggleFavorite: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Context
                    VStack(alignment: .leading, spacing: 8) {
                        Text(vehicle.displayName)
                            .font(.headline)
                            .foregroundColor(.secondary)

                        Text(component.name)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    Divider()

                    // Description
                    Text(spec.description)
                        .font(.title2)
                        .fontWeight(.semibold)

                    // Torque Value - EXTRA LARGE
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Text("\(Int(spec.torqueValue))")
                                .font(.system(size: 64, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)

                            Text(spec.unit.rawValue)
                                .font(.title)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 24)
                    .background(Color(.systemGray6))
                    .cornerRadius(16)

                    // Additional Info
                    if let additionalInfo = spec.additionalInfo {
                        DetailSection(title: "Additional Information", icon: "info.circle") {
                            Text(additionalInfo)
                                .font(.body)
                        }
                    }

                    // Sequence
                    if let sequence = spec.sequence {
                        DetailSection(title: "Tightening Sequence", icon: "arrow.triangle.turn.up.right.diamond") {
                            Text(sequence)
                                .font(.body)
                        }
                    }

                    // Notes
                    if let notes = spec.notes {
                        DetailSection(title: "Notes", icon: "note.text") {
                            Text(notes)
                                .font(.body)
                        }
                    }

                    // Tags
                    if !spec.tags.isEmpty {
                        DetailSection(title: "Tags", icon: "tag") {
                            FlowLayout(spacing: 8) {
                                ForEach(spec.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.system(size: 14, weight: .medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }

                    Spacer(minLength: 40)
                }
                .padding()
            }
            .navigationTitle("Torque Spec")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: onToggleFavorite) {
                        Image(systemName: spec.isFavorite ? AppConstants.Icons.favorite : AppConstants.Icons.notFavorite)
                            .font(.title2)
                            .foregroundColor(spec.isFavorite ? AppConstants.Colors.favoriteYellow : .gray)
                    }
                }
            }
        }
    }
}

struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(title)
                    .font(.headline)
            }

            content
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(.systemGray6))
                .cornerRadius(12)
        }
    }
}

// Simple flow layout for tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}
