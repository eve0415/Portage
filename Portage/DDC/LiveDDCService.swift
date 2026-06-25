import Foundation

final class LiveDDCService: DDCService, @unchecked Sendable {
    private var buses: [String: DisplayBus] = [:]

    func discoverDisplays() async throws -> [DDCDisplayInfo] {
        let ioregServices = AppleSiliconDDC.getIoregServicesForMatching()
        var infos: [DDCDisplayInfo] = []
        var newBuses: [String: DisplayBus] = [:]

        for ioregService in ioregServices {
            guard ioregService.service != nil else { continue }
            guard !ioregService.edidUUID.isEmpty else { continue }

            let info = DDCDisplayInfo(
                edidUUID: ioregService.edidUUID,
                productName: ioregService.productName,
                manufacturer: ioregService.manufacturerID,
                alphanumericSerial: ioregService.alphanumericSerialNumber
            )
            let bus = DisplayBus(ioregService: ioregService, info: info)
            newBuses[info.edidUUID] = bus
            infos.append(info)
        }

        buses = newBuses
        return infos
    }

    func readVCP(_ vcp: UInt8, display: String) async throws -> (current: UInt16, max: UInt16) {
        guard let bus = buses[display] else {
            throw DDCError.serviceUnavailable(monitor: display)
        }
        return try await bus.read(vcp: vcp)
    }

    func writeVCP(_ vcp: UInt8, value: UInt16, display: String) async throws {
        guard let bus = buses[display] else {
            throw DDCError.serviceUnavailable(monitor: display)
        }
        try await bus.write(vcp: vcp, value: value)
    }
}
