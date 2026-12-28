//
//  MKSBSwiftPeriodicModeV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)定期模式数据源（对应 OC `MKSBPeriodicModeV2Model`）
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftPeriodicModeV2Model: MKSBSwiftPeriodicModeModel {

    public override var strategyDataList: [String] {
        ["WIFI", "BLE", "GPS", "WIFI+BLE", "WIFI+GPS", "BLE+GPS", "WIFI+BLE+GPS", "BLE*GPS", "BLE&GPS"]
    }

    public override var intervalPlaceholder: String {
        "1 ~ 1440"
    }

    public override var intervalUnit: String {
        "Mins"
    }

    // MARK: - interface

    override func readStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0320", taskID: .v2ReadPeriodicModePosStrategy, sucBlock: { returnData in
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
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0320", data: value, taskID: .v2ConfigPeriodicModePosStrategy, sucBlock: {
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
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0321", taskID: .v2ReadPeriodicModeReportInterval, sucBlock: { returnData in
            success = true
            // 设备返回单位为秒，页面显示单位为分钟
            let result = returnData["result"] as? [String: Any]
            let interval = MKSBSwiftValue.int(result?["interval"])
            self.interval = String(interval / 60)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configReportInterval() -> Bool {
        var success = false
        // 页面单位为分钟，设备协议单位为秒
        let interval = (Int(self.interval) ?? 0) * 60
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0321", data: value, taskID: .v2ConfigPeriodicModeReportInterval, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func validParams() -> Bool {
        // V2协议上报间隔范围30~86400秒，页面按分钟输入
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 1 && value <= 1440
    }
}
