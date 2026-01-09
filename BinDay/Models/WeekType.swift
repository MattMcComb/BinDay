import Foundation

enum WeekType: String, CaseIterable, Identifiable {
    case weekA
    case weekB

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .weekA: return "Black & Brown"
        case .weekB: return "Blue"
        }
    }

    var bins: [BinType] {
        switch self {
        case .weekA: return [.black, .brown]
        case .weekB: return [.blue]
        }
    }

    var opposite: WeekType {
        switch self {
        case .weekA: return .weekB
        case .weekB: return .weekA
        }
    }
}
