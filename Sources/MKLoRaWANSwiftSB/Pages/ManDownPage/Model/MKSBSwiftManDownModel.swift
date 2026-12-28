//
//  MKSBSwiftManDownModel.swift
//  MKLoRaWANSwiftSB
//
//  V1 协议 ManDown 检测数据源（对应 OC `MKSBManDownDataModel`）
//

import UIKit

import MKBaseSwiftModule

public class MKSBSwiftManDownModel: NSObject {

    /// Man Down Detection
    public var detection: Bool = false

    /// Detection Timeout，1~120
    public var timeout: String = ""

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var strategy: Int = 0

    /// Report Interval，1~8760
    public var interval: String = ""

    /// Notify Event On Man Down Start
    public var start: Bool = false

    /// Notify Event On Man Down End
    public var end: Bool = false

    private let readQueue = DispatchQueue(label: "manDownQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readManDownDetection() {
                self.operationFailedBlock(with: "Read Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.readDetectionTimeout() {
                self.operationFailedBlock(with: "Read Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.readDetectionInterval() {
                self.operationFailedBlock(with: "Read Detection Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configManDownDetection() {
                self.operationFailedBlock(with: "Config Man Down Detection Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Man Down Strategy Error", block: failedBlock)
                return
            }
            if !self.configDetectionTimeout() {
                self.operationFailedBlock(with: "Config Detection Timeout Error", block: failedBlock)
                return
            }
            if !self.configDetectionInterval() {
                self.operationFailedBlock(with: "Config Detection Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readManDownDetection() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readManDownDetection(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.detection = MKSBSwiftValue.bool(result?["detection"])
            self.start = MKSBSwiftValue.bool(result?["start"])
            self.end = MKSBSwiftValue.bool(result?["end"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configManDownDetection() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configManDownDetection(detection, start: start, end: end, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readManDownDetectionTimeout(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeout = MKSBSwiftValue.string(result?["timeout"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetectionTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configManDownDetectionTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readStrategy() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readManDownPositioningStrategy(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.strategy = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configStrategy() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configManDownPositioningStrategy(MKSBSwiftPositioningStrategy(rawValue: strategy) ?? .wifi,
                                                               sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetectionInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readManDownReportInterval(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.interval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetectionInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configManDownReportInterval(Int(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "manDownParams", code: -999, userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 1 || (Int(interval) ?? 0) > 8760 {
            return false
        }
        return true
    }
}
