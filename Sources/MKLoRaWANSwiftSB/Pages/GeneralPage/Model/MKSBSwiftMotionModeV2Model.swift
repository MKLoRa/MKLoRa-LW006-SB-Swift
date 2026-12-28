//
//  MKSBSwiftMotionModeV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)运动模式数据源（对应 OC `MKSBMotionModeV2Model`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftMotionModeV2Model: MKSBSwiftMotionModeModel {

    public override var posStrategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS"]
    }

    public override var posStrategyInTripDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    // MARK: - interface

    override func readMotionModeEvents() -> Bool {
        guard let notifyEventOnStartValue = readEvent(with: "0340", taskID: .v2ReadMotionModeStartEvent) else {
            return false
        }
        guard let fixOnStartValue = readEvent(with: "0341", taskID: .v2ReadMotionModeFixOnStart) else {
            return false
        }
        guard let notifyEventInTripValue = readEvent(with: "0350", taskID: .v2ReadMotionModeTripEvent) else {
            return false
        }
        guard let fixInTripValue = readEvent(with: "0351", taskID: .v2ReadMotionModeFixInTrip) else {
            return false
        }
        guard let notifyEventOnEndValue = readEvent(with: "0360", taskID: .v2ReadMotionModeEndEvent) else {
            return false
        }
        guard let fixOnEndValue = readEvent(with: "0361", taskID: .v2ReadMotionModeFixOnEnd) else {
            return false
        }
        guard let fixOnStationaryValue = readEvent(with: "0370", taskID: .v2ReadMotionModeFixOnStationary) else {
            return false
        }
        self.notifyEventOnStart = notifyEventOnStartValue
        self.fixOnStart = fixOnStartValue
        self.notifyEventInTrip = notifyEventInTripValue
        self.fixInTrip = fixInTripValue
        self.notifyEventOnEnd = notifyEventOnEndValue
        self.fixOnEnd = fixOnEndValue
        self.fixOnStationaryState = fixOnStationaryValue
        return true
    }

    override func configMotionModeEvents() -> Bool {
        if !configEvent(with: "0340", taskID: .v2ConfigMotionModeStartEvent, value: notifyEventOnStart) {
            return false
        }
        if !configEvent(with: "0341", taskID: .v2ConfigMotionModeFixOnStart, value: fixOnStart) {
            return false
        }
        if !configEvent(with: "0350", taskID: .v2ConfigMotionModeTripEvent, value: notifyEventInTrip) {
            return false
        }
        if !configEvent(with: "0351", taskID: .v2ConfigMotionModeFixInTrip, value: fixInTrip) {
            return false
        }
        if !configEvent(with: "0360", taskID: .v2ConfigMotionModeEndEvent, value: notifyEventOnEnd) {
            return false
        }
        if !configEvent(with: "0361", taskID: .v2ConfigMotionModeFixOnEnd, value: fixOnEnd) {
            return false
        }
        if !configEvent(with: "0370", taskID: .v2ConfigMotionModeFixOnStationary, value: fixOnStationaryState) {
            return false
        }
        return true
    }

    override func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0343", taskID: .v2ReadMotionModeNumberOfFixOnStart, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnStart = MKSBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNumberOfFixOnStart() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(numberOfFixOnStart) ?? 0, byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0343", data: value, taskID: .v2ConfigMotionModeNumberOfFixOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPosStrategyOnStart() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0342", taskID: .v2ReadMotionModePosStrategyOnStart, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnStart = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPosStrategyOnStart() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(posStrategyOnStart), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0342", data: value, taskID: .v2ConfigMotionModePosStrategyOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readReportIntervalInTrip() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0353", taskID: .v2ReadMotionModeReportIntervalInTrip, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalInTrip = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configReportIntervalInTrip() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(reportIntervalInTrip) ?? 0, byteLen: 4)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0353", data: value, taskID: .v2ConfigMotionModeReportIntervalInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPosStrategyInTrip() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0352", taskID: .v2ReadMotionModePosStrategyInTrip, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyInTrip = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPosStrategyInTrip() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(posStrategyInTrip), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0352", data: value, taskID: .v2ConfigMotionModePosStrategyInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readTripEndTimeout() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0365", taskID: .v2ReadMotionModeTripEndTimeout, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.tripEndTimeout = MKSBSwiftValue.string(result?["time"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configTripEndTimeout() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tripEndTimeout) ?? 0, byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0365", data: value, taskID: .v2ConfigMotionModeTripEndTimeout, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0364", taskID: .v2ReadMotionModeNumberOfFixOnEnd, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.numberOfFixOnEnd = MKSBSwiftValue.string(result?["number"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNumberOfFixOnEnd() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(numberOfFixOnEnd) ?? 0, byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0364", data: value, taskID: .v2ConfigMotionModeNumberOfFixOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0363", taskID: .v2ReadMotionModeReportIntervalOnEnd, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalOnEnd = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configReportIntervalOnEnd() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(reportIntervalOnEnd) ?? 0, byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0363", data: value, taskID: .v2ConfigMotionModeReportIntervalOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0362", taskID: .v2ReadMotionModePosStrategyOnEnd, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnEnd = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPosStrategyOnEnd() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(posStrategyOnEnd), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0362", data: value, taskID: .v2ConfigMotionModePosStrategyOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readPosStrategyOnStationary() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0371", taskID: .v2ReadMotionModePosStrategyOnStationary, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.posStrategyOnStationary = MKSBSwiftValue.int(result?["strategy"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configPosStrategyOnStationary() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(posStrategyOnStationary), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0371", data: value, taskID: .v2ConfigMotionModePosStrategyOnStationary, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readReportIntervalOnStationary() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0372", taskID: .v2ReadMotionModeReportIntervalOnStationary, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.reportIntervalOnStationary = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configReportIntervalOnStationary() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(reportIntervalOnStationary) ?? 0, byteLen: 2)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0372", data: value, taskID: .v2ConfigMotionModeReportIntervalOnStationary, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    /// 读取单个事件开关，失败返回 nil
    func readEvent(with cmd: String, taskID: MKSBSwiftTaskOperationID) -> Bool? {
        var success = false
        var isOn = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd(cmd, taskID: taskID, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            isOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success ? isOn : nil
    }

    func configEvent(with cmd: String, taskID: MKSBSwiftTaskOperationID, value: Bool) -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd(cmd, data: (value ? "01" : "00"), taskID: taskID, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func validParams() -> Bool {
        guard MKValid.isStringValid(numberOfFixOnStart), let numberOnStart = Int(numberOfFixOnStart),
              numberOnStart >= 1, numberOnStart <= 10 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalInTrip), let intervalInTrip = Int(reportIntervalInTrip),
              intervalInTrip >= 10, intervalInTrip <= 86400 else {
            return false
        }
        guard MKValid.isStringValid(tripEndTimeout), let timeout = Int(tripEndTimeout),
              timeout >= 1, timeout <= 180 else {
            return false
        }
        guard MKValid.isStringValid(numberOfFixOnEnd), let numberOnEnd = Int(numberOfFixOnEnd),
              numberOnEnd >= 1, numberOnEnd <= 10 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalOnEnd), let intervalOnEnd = Int(reportIntervalOnEnd),
              intervalOnEnd >= 10, intervalOnEnd <= 300 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalOnStationary), let intervalOnStationary = Int(reportIntervalOnStationary),
              intervalOnStationary >= 1, intervalOnStationary <= 14400 else {
            return false
        }
        return true
    }
}
