//
//  MKSBSwiftLoRaSettingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)LoRa Setting页面数据源
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// LoRa 设置页面数据模型（V2 协议，对应 OC `MKSBLoRaSettingV2Model`）。
///
/// OC 中 V2 版本的 `readData` / `configData` 与 V1 完全一致，仅下发指令走 V2 协议，
/// 因此这里继承 V1 的读写流程，只重写具体指令与相关差异项。
public class MKSBSwiftLoRaSettingV2Model: MKSBSwiftLoRaSettingModel {

    public override var supportServerPlatform: Bool {
        false
    }

    override var configDevAddrErrorMessage: String {
        "Config DevAddr Error"
    }

    // MARK: - interface

    override func readModem() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0502", taskID: .v2ReadLorawanModem, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            // 协议原值：1:ABP，2:OTAA
            self.modem = MKSBSwiftValue.int(result?["modem"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configModem() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(modem), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0502", data: value, taskID: .v2ConfigLorawanModem, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readRegion() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0501", taskID: .v2ReadLorawanRegion, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.region = MKSBSwiftValue.int(result?["region"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configRegion() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(currentRegion()), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0501", data: value, taskID: .v2ConfigLorawanRegion, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readDevEUI() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0503", taskID: .v2ReadLorawanDEVEUI, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.devEUI = MKSBSwiftValue.string(result?["devEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configDevEUI() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0503", data: devEUI, taskID: .v2ConfigLorawanDEVEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAppEUI() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0504", taskID: .v2ReadLorawanAPPEUI, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appEUI = MKSBSwiftValue.string(result?["appEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAppEUI() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0504", data: appEUI, taskID: .v2ConfigLorawanAPPEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAppKey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0505", taskID: .v2ReadLorawanAPPKEY, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appKey = MKSBSwiftValue.string(result?["appKey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAppKey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0505", data: appKey, taskID: .v2ConfigLorawanAPPKEY, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readDevAddr() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0506", taskID: .v2ReadLorawanDEVADDR, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.devAddr = MKSBSwiftValue.string(result?["devAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configDevAddr() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0506", data: devAddr, taskID: .v2ConfigLorawanDEVADDR, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readAppSkey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0507", taskID: .v2ReadLorawanAPPSKEY, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.appSKey = MKSBSwiftValue.string(result?["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configAppSkey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0507", data: appSKey, taskID: .v2ConfigLorawanAPPSKEY, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readNwkSkey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0508", taskID: .v2ReadLorawanNWKSKEY, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.nwkSKey = MKSBSwiftValue.string(result?["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNwkSkey() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0508", data: nwkSKey, taskID: .v2ConfigLorawanNWKSKEY, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readCHValue() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0520", taskID: .v2ReadLorawanCH, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.CHL = MKSBSwiftValue.int(result?["CHL"])
            self.CHH = MKSBSwiftValue.int(result?["CHH"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configCHValue() -> Bool {
        var success = false
        // 第一字节为范围低值，第二字节为范围高值
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(CHL), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(CHH), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0520", data: value, taskID: .v2ConfigLorawanCH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readDutyStatus() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0523", taskID: .v2ReadLorawanDutyCycle, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.dutyIsOn = MKSBSwiftValue.bool(result?["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configDutyStatus() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0523", data: (dutyIsOn ? "01" : "00"), taskID: .v2ConfigLorawanDutyCycle, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readJoinValue() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0521", taskID: .v2ReadLorawanJoinDR, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.join = MKSBSwiftValue.int(result?["DR"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configJoinValue() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(join ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0521", data: value, taskID: .v2ConfigLorawanJoinDR, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readUplinkStrategy() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0522", taskID: .v2ReadLorawanUplinkStrategy, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.adrIsOn = MKSBSwiftValue.bool(result?["isOn"])
            self.DRL = MKSBSwiftValue.int(result?["DRL"])
            self.DRH = MKSBSwiftValue.int(result?["DRH"])
            // 页面 transmissions 为从 0 开始的索引
            self.transmissions = MKSBSwiftValue.int(result?["transmissions"]) - 1
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configUplinkStrategy() -> Bool {
        var success = false
        // BYTE1:ADR开关，BYTE2:发送次数(1/2)，BYTE3~BYTE4:DR范围(BYTE3为小值)
        let value = MKSwiftBleSDKAdopter.fetchHexValue((adrIsOn ? 1 : 0), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt((transmissions ?? 0) + 1), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL ?? 0), byteLen: 1)
            + MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0522", data: value, taskID: .v2ConfigLorawanUplinkStrategy, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readACKLimit() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("050A", taskID: .v2ReadLorawanADRACKLimit, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.ackLimit = MKSBSwiftValue.string(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configACKLimit() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(ackLimit ?? "") ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("050A", data: value, taskID: .v2ConfigLorawanADRACKLimit, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readACKDelay() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("050B", taskID: .v2ReadLorawanADRACKDelay, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            self.ackDelay = MKSBSwiftValue.string(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configACKDelay() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(ackDelay ?? "") ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("050B", data: value, taskID: .v2ConfigLorawanADRACKDelay, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func restartDevice() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_restartDevice(sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
