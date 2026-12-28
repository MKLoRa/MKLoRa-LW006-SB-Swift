//
//  MKSBSwiftPeriodicModeModel.swift
//  MKLoRaWANSwiftSB
//
//  定期模式数据源（对应 OC `MKSBPeriodicModeModel`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKSBSwiftPeriodicModeModel: NSObject, MKLoRaSwiftPeriodicModePageProtocol {

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS 7:BLE&GPS
    public var strategy: Int = 0

    public var interval: String = ""

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS", "BLE&GPS"]
    }

    public var intervalPlaceholder: String {
        "1 ~ 14400"
    }

    public var intervalUnit: String {
        "Mins"
    }

    let readQueue = DispatchQueue(label: "periodicModeQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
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
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readStrategy() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readPeriodicModePositioningStrategy(sucBlock: { returnData in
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
        MKSBSwiftInterface.sb_configPeriodicModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readPeriodicModeReportInterval(sucBlock: { returnData in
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

    func configReportInterval() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_configPeriodicModeReportInterval(Int64(interval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "periodicModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams() -> Bool {
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 14400
    }
}
