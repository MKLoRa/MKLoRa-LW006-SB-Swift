//
//  MKSBSwiftAlarmFunctionV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)报警功能数据源（对应 OC `MKSBAlarmFunctionV2Model`）
//

import Foundation

import MKLoRaSwiftCommonModule
import MKSwiftBleModule

public class MKSBSwiftAlarmFunctionV2Model: MKSBSwiftAlarmFunctionModel {

    public override var alertAlarmSettingsProtocol: MKLoRaSwiftAlertAlarmSettingsPageProtocol? {
        MKSBSwiftAlertAlarmSettingsV2Model()
    }

    public override var sosAlarmSettingsProtocol: MKLoRaSwiftSosAlarmSettingsPageProtocol? {
        MKSBSwiftSosAlarmSettingsV2Model()
    }

    // MARK: - interface

    override func readAlarmType() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0660", taskID: .v2ReadAlarmType, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.alarmType = MKSBSwiftValue.int(result?["type"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAlarmType() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(alarmType), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0660", data: value, taskID: .v2ConfigAlarmType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readExitAlarmType() -> Bool {
        // SOS报警读取0x0691，其余情况读取Alert报警的0x0681
        let isSos = (alarmType == 2)
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd(isSos ? "0691" : "0681",
                                                   taskID: isSos ? .v2ReadSosExitTime : .v2ReadAlertExitTime,
                                                   sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.exitTime = MKSBSwiftValue.string(result?["exitTime"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configExitAlarmType() -> Bool {
        // SOS报警配置0x0691，其余情况配置Alert报警的0x0681
        let isSos = (alarmType == 2)
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(exitTime) ?? 0, byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd(isSos ? "0691" : "0681",
                                                     data: value,
                                                     taskID: isSos ? .v2ConfigSosExitTime : .v2ConfigAlertExitTime,
                                                     sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
