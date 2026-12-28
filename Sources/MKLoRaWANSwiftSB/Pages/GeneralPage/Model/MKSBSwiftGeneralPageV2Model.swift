//
//  MKSBSwiftGeneralPageV2Model.swift
//  MKLoRaWANSwiftSB
//
//  LW006协议v2.0.3(CMD占2字节)通用设置数据源（对应 OC `MKSBGeneralPageV2Model`）
//

import Foundation

import MKBaseSwiftModule

public class MKSBSwiftGeneralPageV2Model: MKSBSwiftGeneralPageModel {

    // MARK: - interface

    override func readInterval() -> Bool {
        var success = false
        MKSBSwiftV2Interface.sb_v2_readHeartbeatInterval(sucBlock: { returnData in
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

    override func configInterval() -> Bool {
        var success = false
        // 页面单位为分钟，设备协议单位为秒
        let interval = (Int(self.interval) ?? 0) * 60
        MKSBSwiftV2Interface.sb_v2_configHeartbeatInterval(interval, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    override func validParams() -> Bool {
        // V2协议心跳间隔范围300~86400秒，页面按分钟输入
        guard MKValid.isStringValid(interval), let value = Int(interval) else {
            return false
        }
        return value >= 5 && value <= 1440
    }
}
