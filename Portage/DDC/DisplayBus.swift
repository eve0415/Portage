import Foundation

actor DisplayBus {
    nonisolated let info: DDCDisplayInfo
    private let ioregService: AppleSiliconDDC.IOregService

    init(ioregService: AppleSiliconDDC.IOregService, info: DDCDisplayInfo) {
        self.ioregService = ioregService
        self.info = info
    }

    func read(vcp: UInt8) throws -> (current: UInt16, max: UInt16) {
        guard let result = AppleSiliconDDC.read(service: ioregService.service, command: vcp) else {
            throw DDCError.readFailed(vcp: vcp, monitor: info.edidUUID)
        }
        return result
    }

    func write(vcp: UInt8, value: UInt16) throws {
        let ok = AppleSiliconDDC.write(service: ioregService.service, command: vcp, value: value)
        guard ok else {
            throw DDCError.writeFailed(vcp: vcp, value: value, monitor: info.edidUUID)
        }
    }
}
