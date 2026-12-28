//
//  MKSBSwiftDeviceSettingModel.swift
//  MKLoRaWANSwiftSB
//

import Foundation

/// Device Settings 页面数据模型（对应 OC `MKSBDeviceSettingModel`）
public class MKSBSwiftDeviceSettingModel: NSObject {

    /// Current Time Zone
    public var timeZone = 0

    /// 0:10% 1:20% 2:30% 3:40% 4:50% 5:60%
    public var prompt = 0

    /// Low-power Payload
    public var lowPowerPayload = false

    /// 0:No  1:Alarm  2:Normal
    public var buzzer = 0

    /// 0:No   1:Low  2:Medium 3:High
    public var vibration = 0

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeZone() {
                self.operationFailedBlock(with: "Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPrompt() {
                self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                return
            }
            if !self.readBuzzerType() {
                self.operationFailedBlock(with: "Read Buzzer Error", block: failedBlock)
                return
            }
            if !self.readVibrationIntensity() {
                self.operationFailedBlock(with: "Read Vibration Intensity Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readTimeZone() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readTimeZone(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeZone = MKSBSwiftValue.int(result?["timeZone"]) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.lowPowerPayload = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.prompt = MKSBSwiftValue.int(result?["prompt"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBuzzerType() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readBuzzerSoundType(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.buzzer = MKSBSwiftValue.int(result?["buzzer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readVibrationIntensity() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readVibrationIntensity(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.vibration = MKSBSwiftValue.int(result?["intensity"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
