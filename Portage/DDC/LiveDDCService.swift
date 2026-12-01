import Foundation
import os

nonisolated private let logger = Logger(subsystem: "net.eve0415.Portage", category: "ddc.discovery")

final class LiveDDCService: DDCService, @unchecked Sendable {
    private var buses: [String: DisplayBus] = [:]

    func discoverDisplays() async throws -> [DDCDisplayInfo] {
        var displayCount: UInt32 = 0
        CGGetActiveDisplayList(0, nil, &displayCount)
        var displayIDs = [CGDirectDisplayID](repeating: 0, count: Int(displayCount))
        CGGetActiveDisplayList(displayCount, &displayIDs, &displayCount)
        logger.info("CGGetActiveDisplayList returned \(displayCount) displays")

        let matchedServices = AppleSiliconDDC.getServiceMatches(displayIDs: displayIDs)
        logger.info("getServiceMatches returned \(matchedServices.count) matched services")

        var infos: [DDCDisplayInfo] = []
        var newBuses: [String: DisplayBus] = [:]

        for matched in matchedServices {
            let details = matched.serviceDetails
            guard matched.service != nil else {
                logger.debug("Skipping service with nil IOAVService: \(details.productName, privacy: .public)")
                continue
            }
            guard !details.edidUUID.isEmpty else {
                logger.debug("Skipping service with empty EDID UUID: \(details.productName, privacy: .public)")
                continue
            }
            guard !matched.dummy else {
                logger.debug("Skipping dummy display: \(details.productName, privacy: .public)")
                continue
            }

            let info = DDCDisplayInfo(
                edidUUID: details.edidUUID,
                productName: details.productName,
                manufacturer: details.manufacturerID,
                alphanumericSerial: details.alphanumericSerialNumber
            )
            infos.append(info)

            // Health check: probe I2C to detect broken services early
            var probe = [UInt8](repeating: 0, count: 1)
            let probeResult = IOAVServiceReadI2C(matched.service, UInt32(ARM64_DDC_7BIT_ADDRESS), UInt32(ARM64_DDC_DATA_ADDRESS), &probe, 1)
            logger.info("Matched display: \(details.productName, privacy: .public) (\(details.manufacturerID, privacy: .public)) uuid=\(details.edidUUID, privacy: .public) score=\(matched.matchScore) displayID=\(matched.displayID) ddc=\(probeResult == 0)")
            if probeResult != 0 {
                logger.warning("IOAVService I2C unavailable for \(details.productName, privacy: .public) (error=\(probeResult)), skipping DDC for this display")
            } else {
                // Each IOAVService handle is handed to exactly one bus, which serializes all I/O on it.
                nonisolated(unsafe) let service = matched.service
                let bus = DisplayBus(service: service, info: info)
                newBuses[info.edidUUID] = bus
            }
        }

        buses = newBuses
        logger.info("Discovery complete: \(infos.count) displays matched")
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
