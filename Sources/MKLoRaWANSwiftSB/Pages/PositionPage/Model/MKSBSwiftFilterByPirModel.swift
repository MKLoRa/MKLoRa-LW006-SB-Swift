//
//  MKSBSwiftFilterByPirModel.swift
//  MKLoRaWANSwiftSB
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// MK-PIR 过滤页数据模型（对应 OC `MKSBFilterByPirModel`）
public class MKSBSwiftFilterByPirModel: NSObject, MKLoRaSwiftFilterByPirPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// 0:Low delay     1:Medium delay      2:High delay   3:All
    public var delayStatus: Int = 0

    /// 0:Close  1:Open  2:All
    public var doorStatus: Int = 0

    /// 0:Low 1:Medium 2:High 3:All
    public var sensitivity: Int = 0

    /// 0: No motion detected  1:Motion detected   2:All
    public var detection: Int = 0

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterPirQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readDelayStatus() {
                self.operationFailedBlock(with: "Read Delay Status Error", block: failedBlock)
                return
            }

            if !self.readSensorSensitivity() {
                self.operationFailedBlock(with: "Read Sensor Sensitivity Error", block: failedBlock)
                return
            }

            if !self.readDetection() {
                self.operationFailedBlock(with: "Read Detection Status Error", block: failedBlock)
                return
            }

            if !self.readFilterMajor() {
                self.operationFailedBlock(with: "Read Filter By Major Error", block: failedBlock)
                return
            }

            if !self.readFilterMinor() {
                self.operationFailedBlock(with: "Read Filter By Minor Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configDelayStatus() {
                self.operationFailedBlock(with: "Config Delay Status Error", block: failedBlock)
                return
            }

            if !self.configSensorSensitivity() {
                self.operationFailedBlock(with: "Config Sensor Sensitivity Error", block: failedBlock)
                return
            }

            if !self.configDetection() {
                self.operationFailedBlock(with: "Config Detection Status Error", block: failedBlock)
                return
            }

            if !self.configFilterMajor() {
                self.operationFailedBlock(with: "Config Filter By Major Error", block: failedBlock)
                return
            }

            if !self.configFilterMinor() {
                self.operationFailedBlock(with: "Config Filter By Minor Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirStatus(sucBlock: { returnData in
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

    private func configFilterStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByPirStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDelayStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirDelayResponseStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.delayStatus = MKSBSwiftValue.int(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDelayStatus() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByPirDelayResponseStatus(MKSBSwiftDelayResponseStatus(rawValue: delayStatus) ?? .low, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSensorSensitivity() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirSensorSensitivity(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.sensitivity = MKSBSwiftValue.int(result?["sensitivity"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSensorSensitivity() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByPirSensorSensitivity(MKSBSwiftSensorSensitivity(rawValue: sensitivity) ?? .low, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetection() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirDetectionStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.detection = MKSBSwiftValue.int(result?["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetection() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configFilterByPirDetectionStatus(MKSBSwiftDetectionStatus(rawValue: detection) ?? .noMotionDetected, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterMajor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirMajorRange(sucBlock: { returnData in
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

    private func configFilterMajor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            min = MKSBSwiftValue.int(minMajor)
            max = MKSBSwiftValue.int(maxMajor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByPirMajorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterMinor() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readFilterByPirMinorRange(sucBlock: { returnData in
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

    private func configFilterMinor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            min = MKSBSwiftValue.int(minMinor)
            max = MKSBSwiftValue.int(maxMinor)
        } else {
            max = 65535
        }
        MKSBSwiftInterface.sb_configFilterByPirMinorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterPirParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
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
