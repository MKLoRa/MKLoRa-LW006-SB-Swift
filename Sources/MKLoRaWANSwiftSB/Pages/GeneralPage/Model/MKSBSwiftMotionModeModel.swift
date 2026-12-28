//
//  MKSBSwiftMotionModeModel.swift
//  MKLoRaWANSwiftSB
//
//  运动模式数据源（对应 OC `MKSBMotionModeModel` / `MKSBMotionModeEventsModel`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 运动模式事件
public class MKSBSwiftMotionModeEventsModel: NSObject, MKSBSwiftMotionModeEventsProtocol {

    public var notifyEventOnStart = false

    public var fixOnStart = false

    public var notifyEventInTrip = false

    public var fixInTrip = false

    public var notifyEventOnEnd = false

    public var fixOnEnd = false

    public var fixOnStationaryState = false
}

public class MKSBSwiftMotionModeModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStart = false

    public var numberOfFixOnStart = ""

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var posStrategyOnStart = 0

    public var fixInTrip = false

    public var reportIntervalInTrip = ""

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS 7:BLE&GPS
    public var posStrategyInTrip = 0

    public var fixOnEnd = false

    public var tripEndTimeout = ""

    public var numberOfFixOnEnd = ""

    public var reportIntervalOnEnd = ""

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var posStrategyOnEnd = 0

    public var fixOnStationaryState = false

    public var fixOnStationary: Bool {
        get { fixOnStationaryState }
        set { fixOnStationaryState = newValue }
    }

    public var reportIntervalOnStationary = ""

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var posStrategyOnStationary = 0

    public var notifyEventOnStart = false

    public var notifyEventInTrip = false

    public var notifyEventOnEnd = false

    public var posStrategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var posStrategyInTripDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS", "BLE&GPS"]
    }

    public var fixCountOnStartPlaceholder: String {
        "1~255"
    }

    public var tripEndTimeoutPlaceholder: String {
        "3~180"
    }

    public var numberOfFixOnEndPlaceholder: String {
        "1~255"
    }

    let readQueue = DispatchQueue(label: "motionModeQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readMotionModeEvents() {
                self.operationFailedBlock(with: "Read Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Read Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnStart() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalInTrip() {
                self.operationFailedBlock(with: "Read Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyInTrip() {
                self.operationFailedBlock(with: "Read Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.readTripEndTimeout() {
                self.operationFailedBlock(with: "Read Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Read Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Read Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Read Pos-Strategy On End Error", block: failedBlock)
                return
            }
            if !self.readPosStrategyOnStationary() {
                self.operationFailedBlock(with: "Read Pos-Strategy On Stationary Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalOnStationary() {
                self.operationFailedBlock(with: "Read Report Interval On Stationary Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configMotionModeEvents() {
                self.operationFailedBlock(with: "Config Motion Mode Events Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Config Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnStart() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Start Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalInTrip() {
                self.operationFailedBlock(with: "Config Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyInTrip() {
                self.operationFailedBlock(with: "Config Pos-Strategy In Trip Error", block: failedBlock)
                return
            }
            if !self.configTripEndTimeout() {
                self.operationFailedBlock(with: "Config Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Config Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Config Report Interval On End Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnEnd() {
                self.operationFailedBlock(with: "Config Pos-Strategy On End Error", block: failedBlock)
                return
            }
            if !self.configPosStrategyOnStationary() {
                self.operationFailedBlock(with: "Config Pos-Strategy On Stationary Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalOnStationary() {
                self.operationFailedBlock(with: "Config Report Interval On Stationary Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readMotionModeEvents() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeEvents(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.notifyEventOnStart = MKSBSwiftValue.bool(result?["notifyEventOnStart"])
            self.fixOnStart = MKSBSwiftValue.bool(result?["fixOnStart"])
            self.notifyEventInTrip = MKSBSwiftValue.bool(result?["notifyEventInTrip"])
            self.fixInTrip = MKSBSwiftValue.bool(result?["fixInTrip"])
            self.notifyEventOnEnd = MKSBSwiftValue.bool(result?["notifyEventOnEnd"])
            self.fixOnEnd = MKSBSwiftValue.bool(result?["fixOnEnd"])
            self.fixOnStationaryState = MKSBSwiftValue.bool(result?["fixOnStationaryState"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configMotionModeEvents() -> Bool {
        var success = false
        let eventModel = MKSBSwiftMotionModeEventsModel()
        eventModel.notifyEventOnStart = notifyEventOnStart
        eventModel.fixOnStart = fixOnStart
        eventModel.notifyEventInTrip = notifyEventInTrip
        eventModel.fixInTrip = fixInTrip
        eventModel.notifyEventOnEnd = notifyEventOnEnd
        eventModel.fixOnEnd = fixOnEnd
        eventModel.fixOnStationaryState = fixOnStationaryState
        MKSBSwiftInterface.sb_configMotionModeEvents(eventModel, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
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

    func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeNumberOfFixOnStart(Int(numberOfFixOnStart) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPosStrategyOnStart() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModePosStrategyOnStart(sucBlock: { returnData in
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

    func configPosStrategyOnStart() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: posStrategyOnStart) ?? .wifi
        MKSBSwiftInterface.sb_configMotionModePosStrategyOnStart(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readReportIntervalInTrip() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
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

    func configReportIntervalInTrip() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeReportIntervalInTrip(Int64(reportIntervalInTrip) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPosStrategyInTrip() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModePosStrategyInTrip(sucBlock: { returnData in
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

    func configPosStrategyInTrip() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: posStrategyInTrip) ?? .wifi
        MKSBSwiftInterface.sb_configMotionModePosStrategyInTrip(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readTripEndTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeTripEndTimeout(sucBlock: { returnData in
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

    func configTripEndTimeout() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeTripEndTimeout(Int(tripEndTimeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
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

    func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeNumberOfFixOnEnd(Int(numberOfFixOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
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

    func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeReportIntervalOnEnd(Int(reportIntervalOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPosStrategyOnEnd() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModePosStrategyOnEnd(sucBlock: { returnData in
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

    func configPosStrategyOnEnd() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: posStrategyOnEnd) ?? .wifi
        MKSBSwiftInterface.sb_configMotionModePosStrategyOnEnd(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readPosStrategyOnStationary() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModePosStrategyOnStationary(sucBlock: { returnData in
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

    func configPosStrategyOnStationary() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: posStrategyOnStationary) ?? .wifi
        MKSBSwiftInterface.sb_configMotionModePosStrategyOnStationary(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readReportIntervalOnStationary() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readMotionModeReportIntervalOnStationary(sucBlock: { returnData in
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

    func configReportIntervalOnStationary() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configMotionModeReportIntervalOnStationary(Int(reportIntervalOnStationary) ?? 0, sucBlock: {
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
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        guard MKValid.isStringValid(numberOfFixOnStart), let numberOnStart = Int(numberOfFixOnStart),
              numberOnStart >= 1, numberOnStart <= 255 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalInTrip), let intervalInTrip = Int(reportIntervalInTrip),
              intervalInTrip >= 10, intervalInTrip <= 86400 else {
            return false
        }
        guard MKValid.isStringValid(tripEndTimeout), let timeout = Int(tripEndTimeout),
              timeout >= 3, timeout <= 180 else {
            return false
        }
        guard MKValid.isStringValid(numberOfFixOnEnd), let numberOnEnd = Int(numberOfFixOnEnd),
              numberOnEnd >= 1, numberOnEnd <= 255 else {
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
