//
//  MKSBSwiftTimingModeModel.swift
//  MKLoRaWANSwiftSB
//
//  定时模式数据源（对应 OC `MKSBTimingModeModel` / `MKSBTimingModeTimePointModel`）
//

import Foundation

import MKLoRaSwiftCommonModule

/// 定时模式上报时间点模型（对应 OC `MKSBTimingModeTimePointModel`）
public typealias MKSBSwiftTimingModeTimePointModel = MKLoRaSwiftTimingModeTimePointModel

extension MKLoRaSwiftTimingModeTimePointModel: MKSBSwiftTimingModeReportingTimePointProtocol {}

public class MKSBSwiftTimingModeModel: NSObject, MKLoRaSwiftTimingModePageProtocol {

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+GPS 4:BLE+GPS 5:WIFI+BLE 6:WIFI+BLE+GPS
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimingModeTimePointModel] = []

    public var maxPointList: Int = 10

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+GPS", "BLE+GPS", "WIFI+BLE", "WIFI+BLE+GPS"]
    }

    public var timePointMinuteGearList: [String]? {
        ["00", "15", "30", "45"]
    }

    let readQueue = DispatchQueue(label: "timingModeQueue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readReportingTimePoint() {
                self.operationFailedBlock(with: "Read Reporting Time Point Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingModeTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configReportingTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Reporting Time Point Error", block: failedBlock)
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
        MKSBSwiftInterface.sb_readTimingModePositioningStrategy(sucBlock: { returnData in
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
        MKSBSwiftInterface.sb_configTimingModePositioningStrategy(strategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readReportingTimePoint() -> Bool {
        var success = false
        MKSBSwiftInterface.sb_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for params in pointList {
                let pointModel = MKSBSwiftTimingModeTimePointModel()
                pointModel.hour = MKSBSwiftValue.int(params["hour"])
                pointModel.minuteGear = MKSBSwiftValue.int(params["minuteGear"])
                tempList.append(pointModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var success = false
        let dataList: [MKSBSwiftTimingModeReportingTimePointProtocol] = pointList.compactMap {
            $0 as? MKSBSwiftTimingModeReportingTimePointProtocol
        }
        MKSBSwiftInterface.sb_configTimingModeReportingTimePoint(dataList, sucBlock: {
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
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
