//
//  MKSBSwiftSosAlarmSettingsV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)SOS报警设置数据源（对应 OC `MKSBSosAlarmSettingsV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftSosAlarmSettingsV2Model: MKSBSwiftSosAlarmSettingsModel {

    // MARK: - interface

    public override func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTriggerMode() {
                self.operationFailedBlock(with: "Read Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
                return
            }
            if !self.readStartEvent() {
                self.operationFailedBlock(with: "Read Notify Event Error", block: failedBlock)
                return
            }
            if !self.readEndEvent() {
                self.operationFailedBlock(with: "Read Notify Event Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public override func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configTriggerMode() {
                self.operationFailedBlock(with: "Config Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            if !self.configStartEvent() {
                self.operationFailedBlock(with: "Config Notify Event Error", block: failedBlock)
                return
            }
            if !self.configEndEvent() {
                self.operationFailedBlock(with: "Config Notify Event Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    override func readTriggerMode() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0690", taskID: .v2ReadSosTriggerMode, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.mode = MKSBSwiftValue.int(result?["mode"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configTriggerMode() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0690", data: value, taskID: .v2ConfigSosTriggerMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0692", taskID: .v2ReadSosPosStrategy, sucBlock: { returnData in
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

    override func configStrategy() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0692", data: value, taskID: .v2ConfigSosPosStrategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readReportInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0693", taskID: .v2ReadSosReportInterval, sucBlock: { returnData in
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

    override func configReportInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval) ?? 0, byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0693", data: value, taskID: .v2ConfigSosReportInterval, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readStartEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0694", taskID: .v2ReadSosStartEvent, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configStartEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0694", data: (start ? "01" : "00"), taskID: .v2ConfigSosStartEvent, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readEndEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0695", taskID: .v2ReadSosEndEvent, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.end = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configEndEvent() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0695", data: (end ? "01" : "00"), taskID: .v2ConfigSosEndEvent, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKLoRaSosAlarmSettingsPageProtocol optional

    public override var strategyDataList: [String]? {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS"]
    }

    public override var triggerModeDataList: [String]? {
        ["Single Click", "Double Click", "Triple Click", "4 Clicks", "5 Clicks", "6 Clicks",
         "7 Clicks", "8 Clicks", "9 Clicks", "10 Clicks",
         "Long Press 1s", "Long Press 2s", "Long Press 3s", "Long Press 4s", "Long Press 5s",
         "Long Press 6s", "Long Press 7s", "Long Press 8s", "Long Press 9s", "Long Press 10s"]
    }
}
