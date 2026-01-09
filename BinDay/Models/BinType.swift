import SwiftUI

enum BinType: String, CaseIterable, Identifiable {
    case black
    case blue
    case brown

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .black: return "General Waste"
        case .blue: return "Paper Recycling"
        case .brown: return "Food Waste"
        }
    }

    var color: Color {
        switch self {
        case .black: return .black
        case .blue: return .blue
        case .brown: return .brown
        }
    }

    var iconName: String {
        switch self {
        case .black: return "trash.fill"
        case .blue: return "newspaper.fill"
        case .brown: return "leaf.fill"
        }
    }
}
