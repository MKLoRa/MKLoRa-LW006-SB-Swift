//
//  MKSBSwiftAlertAlarmSettingsModel.swift
//  MKLoRaWANSwiftSB
//
//  Alert 报警设置数据源（对应 OC `MKSBAlertAlarmSettingsModel`）
//

import Foundation

import MKLoRaSwiftCommonModule

public class MKSBSwiftAlertAlarmSettingsModel: NSObject, MKLoRaSwiftAlertAlarmSettingsPageProtocol {

    /// 0:Single Click  1:Double Click  2:Long Press 1s 3:Long Press 2s 4:Long Press 3s
    public var mode: Int = 0

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var strategy: Int = 0

    public var start: Bool = false

    public var end: Bool = false

    // MARK: - MKLoRaAlertAlarmSettingsPageProtocol optional

    public var strategyDataList: [String]? {
        nil
    }

    public var triggerModeDataList: [String]? {
        nil
    }

    let readQueue = DispatchQueue(label: "AlertAlarmSettingsQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTriggerMode() {
                self.operationFailedBlock(with: "Read Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readNotifyEvent() {
                self.operationFailedBlock(with: "Read Notify Event Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTriggerMode() {
                self.operationFailedBlock(with: "Config Trigger Mode Error", block: failedBlock)
                return
            }
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configNotifyEvent() {
                self.operationFailedBlock(with: "Config Notify Event Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readTriggerMode() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAlertAlarmTriggerMode(sucBlock: { returnData in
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

    func configTriggerMode() -> Bool {
        var success = false
        let triggerMode = MKSBSwiftAlertAlarmTriggerMode(rawValue: mode) ?? .singleClick
        MKSBSwiftInterface.sb_configAlertAlarmTriggerMode(triggerMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readStrategy() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAlertAlarmPositioningStrategy(sucBlock: { returnData in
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

    func configStrategy() -> Bool {
        var success = false
        let strategy = MKSBSwiftPositioningStrategy(rawValue: self.strategy) ?? .wifi
        MKSBSwiftInterface.sb_configAlertAlarmPositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readNotifyEvent() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readAlertAlarmNotifyStatus(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.start = MKSBSwiftValue.bool(result?["start"])
            self.end = MKSBSwiftValue.bool(result?["end"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configNotifyEvent() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configAlertAlarmNotifyEventWithStart(start, end: end, sucBlock: {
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
            let error = NSError(domain: "AlertAlarmSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
