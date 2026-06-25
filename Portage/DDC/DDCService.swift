import Foundation

enum DDCError: Error, Sendable {
    case communicationFailed(monitor: String)
    case readFailed(vcp: UInt8, monitor: String)
    case writeFailed(vcp: UInt8, value: UInt16, monitor: String)
    case serviceUnavailable(monitor: String)
}

struct DDCDisplayInfo: Sendable, Identifiable {
    let edidUUID: String
    let productName: String
    let manufacturer: String
    let alphanumericSerial: String
    var id: String { edidUUID }
}

nonisolated protocol DDCService: Sendable {
    func discoverDisplays() async throws -> [DDCDisplayInfo]
    func readVCP(_ vcp: UInt8, display: String) async throws -> (current: UInt16, max: UInt16)
    func writeVCP(_ vcp: UInt8, value: UInt16, display: String) async throws
}
