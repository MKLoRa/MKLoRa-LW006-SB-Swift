//
//  MKSBSwiftTimeSegmentedV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)定时+定期模式数据源（对应 OC `MKSBTimeSegmentedV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftTimeSegmentedV2Model: NSObject, MKLoRaSwiftTimeSegmentedPageProtocol {

    /// 0:WIFI 1:BLE 2:GPS 3:WIFI+BLE 4:WIFI+GPS 5:BLE+GPS 6:WIFI+BLE+GPS 7:BLE*GPS 8:BLE&GPS
    public var strategy: Int = 0

    public var pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []

    public var maxPointList: Int = 3

    public var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    public var pageTitle: String {
        "Time-Segmented Mode"
    }

    let readQueue = DispatchQueue(label: "timeSegmentedModeV2Queue")

    let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPosStrategy() {
                self.operationFailedBlock(with: "Read Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.readTimePeriod() {
                self.operationFailedBlock(with: "Read Time Period Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(pointList) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configPosStrategy() {
                self.operationFailedBlock(with: "Config Positioning Strategy Error", block: failedBlock)
                return
            }
            if !self.configTimePeriod(pointList) {
                self.operationFailedBlock(with: "Config Time Period Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    func readPosStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0380", taskID: .v2ReadTimeSegmentedModePosStrategy, sucBlock: { returnData in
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

    func configPosStrategy() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0380", data: value, taskID: .v2ConfigTimeSegmentedModePosStrategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func readTimePeriod() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0381", taskID: .v2ReadTimeSegmentedModeTimePeriod, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let periodList = result?["periodList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimeSegmentedTimePeriodModel] = []
            for periodDic in periodList {
                // 设备返回单位为分钟，页面按小时+分钟档位显示
                let startMinuteOfDay = MKSBSwiftValue.int(periodDic["start"])
                let endMinuteOfDay = MKSBSwiftValue.int(periodDic["end"])
                let periodModel = MKLoRaSwiftTimeSegmentedTimePeriodModel()
                periodModel.startHour = startMinuteOfDay / 60
                periodModel.startMinuteGear = startMinuteOfDay % 60
                periodModel.endHour = endMinuteOfDay / 60
                periodModel.endMinuteGear = endMinuteOfDay % 60
                periodModel.interval = MKSBSwiftValue.int(periodDic["interval"])
                tempList.append(periodModel)
            }
            self.pointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    func configTimePeriod(_ pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel]) -> Bool {
        var success = false
        // 每组8字节：起始时间(2字节)+结束时间(2字节)+上报间隔(4字节)，无时间段时下发空数据
        var dataString = ""
        for periodModel in pointList {
            let startMinuteOfDay = periodModel.startHour * 60 + periodModel.startMinuteGear
            let endMinuteOfDay = periodModel.endHour * 60 + periodModel.endMinuteGear
            dataString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(startMinuteOfDay), byteLen: 2)
            dataString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(endMinuteOfDay), byteLen: 2)
            dataString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(periodModel.interval), byteLen: 4)
        }
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0381", data: dataString, taskID: .v2ConfigTimeSegmentedModeTimePeriod, sucBlock: {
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
            let error = NSError(domain: "timeSegmentedModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    func validParams(_ pointList: [MKLoRaSwiftTimeSegmentedTimePeriodModel]) -> Bool {
        // 协议最多支持3个时间段
        guard pointList.count <= 3 else {
            return false
        }
        for periodModel in pointList {
            let startMinuteOfDay = periodModel.startHour * 60 + periodModel.startMinuteGear
            let endMinuteOfDay = periodModel.endHour * 60 + periodModel.endMinuteGear
            // 起始、结束时间范围0~1440分钟
            if startMinuteOfDay < 0 || startMinuteOfDay > 1440 {
                return false
            }
            if endMinuteOfDay < 0 || endMinuteOfDay > 1440 {
                return false
            }
            // 结束时间必须大于起始时间
            if endMinuteOfDay <= startMinuteOfDay {
                return false
            }
            // 上报间隔范围30~86400秒
            if periodModel.interval < 30 || periodModel.interval > 86400 {
                return false
            }
        }
        return true
    }
}
