//
//  Constants.swift
//  TorqueSpecs
//
//  App-wide constants and styling
//

import SwiftUI

struct AppConstants {
    // MARK: - Typography (Shop-optimized)
    struct Typography {
        static let torqueValueSize: CGFloat = 32      // Large, bold torque values
        static let specDescriptionSize: CGFloat = 18  // Spec descriptions
        static let additionalInfoSize: CGFloat = 16   // Additional info
        static let bodyTextSize: CGFloat = 16         // Standard body text
        static let captionSize: CGFloat = 14          // Captions and metadata

        static let torqueValueWeight: Font.Weight = .bold
        static let specDescriptionWeight: Font.Weight = .medium
    }

    // MARK: - Spacing
    struct Spacing {
        static let minimumTapTarget: CGFloat = 44
        static let cardPadding: CGFloat = 16
        static let sectionSpacing: CGFloat = 20
        static let itemSpacing: CGFloat = 12
    }

    // MARK: - Colors
    struct Colors {
        static let favoriteYellow = Color.yellow
        static let criticalRed = Color.red
        static let accentBlue = Color.blue
    }

    // MARK: - Icons
    struct Icons {
        static let favorite = "star.fill"
        static let notFavorite = "star"
        static let search = "magnifyingglass"
        static let vehicle = "car.fill"
        static let favorites = "star.circle.fill"
        static let add = "plus.circle.fill"
        static let edit = "pencil"
        static let delete = "trash"
    }
}
