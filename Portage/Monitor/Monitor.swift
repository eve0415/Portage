import Foundation

struct MonitorConfig: Codable, Identifiable, Sendable {
    var id: String { edidUUID }
    let edidUUID: String
    let alphanumericSerial: String
    var displayName: String
    let manufacturer: String
    var inputMappings: [InputMapping]
    var currentInputValue: UInt16?
}
