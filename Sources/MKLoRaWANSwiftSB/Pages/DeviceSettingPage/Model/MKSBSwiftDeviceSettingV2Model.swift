//
//  MKSBSwiftDeviceSettingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)Device Settings数据源
//
//  V2协议没有全局的Buzzer/Vibration Intensity指令，蜂鸣器与马达强度只在
//  Alert(0x068B/0x068C)、SOS(0x069B/0x069C)报警参数中单独配置
//

import Foundation

/// V2 协议 Device Settings 页面数据模型（对应 OC `MKSBDeviceSettingV2Model`）
public class MKSBSwiftDeviceSettingV2Model: MKSBSwiftDeviceSettingModel {

    private let v2ReadQueue = DispatchQueue(label: "deviceSettingV2Queue")

    private let v2Semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
    }

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        v2ReadQueue.async {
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
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readTimeZone() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readTimeZone(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.timeZone = MKSBSwiftValue.int(result?["timeZone"]) + 24
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.lowPowerPayload = MKSBSwiftValue.bool(result?["isOn"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.prompt = MKSBSwiftValue.int(result?["prompt"])
            self.v2Semaphore.signal()
        }, failedBlock: { _ in
            self.v2Semaphore.signal()
        })

        _ = v2Semaphore.wait(timeout: .distantFuture)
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
