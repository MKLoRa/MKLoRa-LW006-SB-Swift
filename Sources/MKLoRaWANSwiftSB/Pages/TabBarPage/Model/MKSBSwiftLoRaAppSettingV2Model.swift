//
//  MKSBSwiftLoRaAppSettingV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)LoRa Application页面数据源
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// Application Settings 页面数据模型（V2 协议，对应 OC `MKSBLoRaAppSettingV2Model`）。
///
/// OC 中 V2 版本的读取/配置流程与 V1 一致，仅下发指令走 V2 协议，这里只重写具体指令。
public class MKSBSwiftLoRaAppSettingV2Model: MKSBSwiftLoRaAppSettingModel {

    public override func pushToMessageTypePage(from controller: UIViewController) {
        MainActor.assumeIsolated {
            let vc = MKSBSwiftMessageTypeV2Controller()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - interface

    override func readTimeSyncInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0540", taskID: .v2ReadLorawanTimeSyncInterval, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            // 单位：小时，0 为不启用
            self.timeSyncInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configTimeSyncInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(timeSyncInterval) ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0540", data: value, taskID: .v2ConfigLorawanTimeSyncInterval, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func readNetworkCheckInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readDataWithCmd("0541", taskID: .v2ReadLorawanNetworkCheckInterval, sucBlock: { returnData in
            success = true
            let result = returnData["result"] as? [String: Any]
            // 单位：小时，0 为不启用
            self.checkInterval = MKSBSwiftValue.string(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func configNetworkCheckInterval() -> Bool {
        var success = false
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(Int(checkInterval) ?? 0), byteLen: 1)
        MKSBSwiftV2Interface.sb_v2_configDataWithCmd("0541", data: value, taskID: .v2ConfigLorawanNetworkCheckInterval, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }
}
