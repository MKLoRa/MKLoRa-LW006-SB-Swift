//
//  MKSBSwiftTimingModeV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)定时模式数据源（对应 OC `MKSBTimingModeV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftTimingModeV2Model: MKSBSwiftTimingModeModel {

    public override var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS"]
    }

    // MARK: - interface

    override func readStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0330", taskID: .v2ReadTimingModePosStrategy, sucBlock: { returnData in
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
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0330", data: value, taskID: .v2ConfigTimingModePosStrategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readReportingTimePoint() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0331", taskID: .v2ReadTimingModeTimePoint, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [Any] ?? []
            var tempList: [MKLoRaSwiftTimingModeTimePointModel] = []
            for point in pointList {
                let minuteOfDay = MKSBSwiftValue.int(point)
                let pointModel = MKSBSwiftTimingModeTimePointModel()
                pointModel.hour = minuteOfDay / 60
                let gear = (minuteOfDay % 60) / 15
                pointModel.minuteGear = (gear > 3) ? 3 : gear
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

    override func configReportingTimePoint(_ pointList: [MKLoRaSwiftTimingModeTimePointModel]) -> Bool {
        var success = false
        var dataString = ""
        for pointModel in pointList {
            var minuteOfDay = pointModel.hour * 60 + pointModel.minuteGear * 15
            if minuteOfDay <= 0 {
                // 0点0分按照协议用1440表示当天24:00:00
                minuteOfDay = 1440
            }
            dataString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(minuteOfDay), byteLen: 2)
        }
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0331", data: dataString, taskID: .v2ConfigTimingModeTimePoint, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
