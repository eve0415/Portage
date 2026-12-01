import Foundation

let VCP_INPUT_SOURCE: UInt8 = 0x60

nonisolated struct InputMapping: Codable, Identifiable, Sendable, Hashable {
    let id: UUID
    var ddcValue: UInt16
    var label: String

    init(ddcValue: UInt16, label: String) {
        self.id = UUID()
        self.ddcValue = ddcValue
        self.label = label
    }
}

nonisolated enum KnownManufacturer: String, CaseIterable, Sendable {
    case msi = "MSI"
    case benQ = "BNQ"
    case dell = "DEL"
    case lg = "GSM"
}

nonisolated enum ManufacturerInputTable {
    static let defaults: [KnownManufacturer: [InputMapping]] = [
        .msi: [
            InputMapping(ddcValue: 5, label: "HDMI-1"),
            InputMapping(ddcValue: 6, label: "HDMI-2"),
            InputMapping(ddcValue: 7, label: "DisplayPort"),
            InputMapping(ddcValue: 8, label: "USB-C"),
        ],
        .benQ: [
            InputMapping(ddcValue: 17, label: "HDMI-1"),
            InputMapping(ddcValue: 18, label: "HDMI-2"),
            InputMapping(ddcValue: 19, label: "USB-C"),
        ],
        .dell: [
            InputMapping(ddcValue: 15, label: "DisplayPort-1"),
            InputMapping(ddcValue: 16, label: "DisplayPort-2"),
            InputMapping(ddcValue: 17, label: "HDMI-1"),
            InputMapping(ddcValue: 18, label: "HDMI-2"),
            InputMapping(ddcValue: 27, label: "USB-C"),
        ],
        .lg: [
            InputMapping(ddcValue: 15, label: "DisplayPort-1"),
            InputMapping(ddcValue: 16, label: "DisplayPort-2"),
            InputMapping(ddcValue: 17, label: "HDMI-1"),
            InputMapping(ddcValue: 18, label: "HDMI-2"),
        ],
    ]

    static let standardMCCS: [InputMapping] = [
        InputMapping(ddcValue: 15, label: "DisplayPort-1"),
        InputMapping(ddcValue: 16, label: "DisplayPort-2"),
        InputMapping(ddcValue: 17, label: "HDMI-1"),
        InputMapping(ddcValue: 18, label: "HDMI-2"),
    ]

    static func defaultMappings(for manufacturerID: String) -> [InputMapping] {
        guard let known = KnownManufacturer(rawValue: manufacturerID) else {
            return standardMCCS
        }
        return defaults[known] ?? standardMCCS
    }
}
