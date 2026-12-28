//
//  MKSBSwiftAxisSettingDataModel.swift
//  MKLoRaWANSwiftSB
//
//  3-Axis Settings 页数据模型（对应 OC `MKSBAxisSettingDataModel`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKSBSwiftAxisSettingDataModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    /// Motion Wakeup Threshold
    public var wakeupThreshold: String = ""

    /// Motion Wakeup Duration
    public var wakeupDuration: String = ""

    /// Motion Threshold
    public var motionThreshold: String = ""

    /// Motion Duration
    public var motionDuration: String = ""

    let readQueue = DispatchQueue(label: "axisSettingQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupConditions() {
                self.operationFailedBlock(with: "Read Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.readMotionConditions() {
                self.operationFailedBlock(with: "Read Motion Conditions Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configWakeupConditions() {
                self.operationFailedBlock(with: "Config Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.configMotionConditions() {
                self.operationFailedBlock(with: "Config Motion Conditions Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readWakeupConditions() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.wakeupThreshold = MKSBSwiftValue.string(result?["threshold"])
            self.wakeupDuration = MKSBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configWakeupConditions() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configThreeAxisWakeupConditions(Int(wakeupThreshold) ?? 0,
                                                             duration: Int(wakeupDuration) ?? 0,
                                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readMotionConditions() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.motionThreshold = MKSBSwiftValue.string(result?["threshold"])
            self.motionDuration = MKSBSwiftValue.string(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configMotionConditions() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configThreeAxisMotionParameters(Int(motionThreshold) ?? 0,
                                                             duration: Int(motionDuration) ?? 0,
                                                             sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "axisSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func checkParams() -> Bool {
        guard MKValid.isStringValid(wakeupThreshold), let wakeupThresholdValue = Int(wakeupThreshold),
              wakeupThresholdValue >= 1, wakeupThresholdValue <= 20 else {
            return false
        }
        guard MKValid.isStringValid(wakeupDuration), let wakeupDurationValue = Int(wakeupDuration),
              wakeupDurationValue >= 1, wakeupDurationValue <= 10 else {
            return false
        }
        guard MKValid.isStringValid(motionThreshold), let motionThresholdValue = Int(motionThreshold),
              motionThresholdValue >= 10, motionThresholdValue <= 250 else {
            return false
        }
        guard MKValid.isStringValid(motionDuration), let motionDurationValue = Int(motionDuration),
              motionDurationValue >= 1, motionDurationValue <= 50 else {
            return false
        }
        return true
    }
}
