//
//  MKSBSwiftFilterByBeaconModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// iBeacon / BXP-iBeacon 过滤页数据模型（对应 OC `MKSBFilterByBeaconModel`）
public class MKSBSwiftFilterByBeaconModel: NSObject, MKLoRaSwiftFilterByBeaconPageProtocol {

    public var pageTitle: String = ""

    public var pageType: MKLoRaSwiftFilterByBeaconPageType = .beacon

    public var isOn: Bool = false

    public var uuid: String = ""

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterBeaconQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            readBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            readBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            configBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            configBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    // MARK: - iBeacon

    private func readBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBeaconFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBeaconStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMajor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let min = MKSBSwiftValue.int(result?["minValue"])
            let max = MKSBSwiftValue.int(result?["maxValue"])
            if min == 0 && max == 65535 {
                self.minMajor = ""
                self.maxMajor = ""
            } else {
                self.minMajor = MKSBSwiftValue.string(result?["minValue"])
                self.maxMajor = MKSBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMajor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            min = MKSBSwiftValue.int(minMajor)
            max = MKSBSwiftValue.int(maxMajor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByBeaconMajorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMinor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let min = MKSBSwiftValue.int(result?["minValue"])
            let max = MKSBSwiftValue.int(result?["maxValue"])
            if min == 0 && max == 65535 {
                self.minMinor = ""
                self.maxMinor = ""
            } else {
                self.minMinor = MKSBSwiftValue.string(result?["minValue"])
                self.maxMinor = MKSBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMinor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            min = MKSBSwiftValue.int(minMinor)
            max = MKSBSwiftValue.int(maxMinor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByBeaconMinorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterUUID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKSBSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterUUID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - BXP-iBeacon

    private func readBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBXPBeaconStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.isOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByBXPBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMajor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBXPBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let min = MKSBSwiftValue.int(result?["minValue"])
            let max = MKSBSwiftValue.int(result?["maxValue"])
            if min == 0 && max == 65535 {
                self.minMajor = ""
                self.maxMajor = ""
            } else {
                self.minMajor = MKSBSwiftValue.string(result?["minValue"])
                self.maxMajor = MKSBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMajor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            min = MKSBSwiftValue.int(minMajor)
            max = MKSBSwiftValue.int(maxMajor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByBXPBeaconMajorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMinor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBXPBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let min = MKSBSwiftValue.int(result?["minValue"])
            let max = MKSBSwiftValue.int(result?["maxValue"])
            if min == 0 && max == 65535 {
                self.minMinor = ""
                self.maxMinor = ""
            } else {
                self.minMinor = MKSBSwiftValue.string(result?["minValue"])
                self.maxMinor = MKSBSwiftValue.string(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMinor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            min = MKSBSwiftValue.int(minMinor)
            max = MKSBSwiftValue.int(maxMinor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByBXPBeaconMinorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByBXPBeaconUUID(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.uuid = MKSBSwiftValue.string(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByBXPBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterBeaconParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if uuid.count > 32 || uuid.count % 2 != 0 {
            return false
        }
        if MKValid.isStringValid(minMinor) && !MKValid.isStringValid(maxMinor) {
            return false
        }
        if !MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            return false
        }
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            if MKSBSwiftValue.int(minMinor) < 0 || MKSBSwiftValue.int(minMinor) > 65535 {
                return false
            }
            if MKSBSwiftValue.int(maxMinor) < MKSBSwiftValue.int(minMinor) || MKSBSwiftValue.int(maxMinor) > 65535 {
                return false
            }
        }

        if MKValid.isStringValid(minMajor) && !MKValid.isStringValid(maxMajor) {
            return false
        }
        if !MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            return false
        }
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            if MKSBSwiftValue.int(minMajor) < 0 || MKSBSwiftValue.int(minMajor) > 65535 {
                return false
            }
            if MKSBSwiftValue.int(maxMajor) < MKSBSwiftValue.int(minMajor) || MKSBSwiftValue.int(maxMajor) > 65535 {
                return false
            }
        }

        return true
    }
}
